#![windows_subsystem = "windows"]

use std::ffi::{OsStr, OsString};
use std::io::Write;
use std::os::windows::ffi::{OsStrExt, OsStringExt};
use std::os::windows::process::CommandExt;
use std::path::PathBuf;
use std::process::Command;
use std::{env, io, process};

const CREATE_NO_WINDOW: u32 = 0x0800_0000;
const CREATE_NEW_CONSOLE: u32 = 0x0000_0010;
const ATTACH_PARENT_PROCESS: u32 = u32::MAX;
const MB_ICONERROR: u32 = 0x10;

#[link(name = "kernel32")]
unsafe extern "system" {
    fn GetSystemDirectoryW(buffer: *mut u16, size: u32) -> u32;
    fn AttachConsole(process_id: u32) -> i32;
}

#[link(name = "user32")]
unsafe extern "system" {
    fn MessageBoxW(window: isize, text: *const u16, title: *const u16, flags: u32) -> i32;
}

fn main() {
    let mut args: Vec<OsString> = env::args_os().skip(1).collect();
    if args.is_empty() {
        args.push("-GUI".into());
    }

    let read_only = args
        .iter()
        .any(|arg| is_arg(arg, "-List") || is_arg(arg, "-Status"));
    let graphical = !read_only && args.iter().any(|arg| is_arg(arg, "-GUI"));
    // Join a caller's console when invoked from the command line.
    let attached = !graphical && unsafe { AttachConsole(ATTACH_PARENT_PROCESS) } != 0;
    if args.len() == 1 && is_arg(&args[0], "--version") {
        let _ = writeln!(io::stdout(), "WinNow 1.7.6B - Linux & App Updates");
        return;
    }

    let flags = if graphical {
        CREATE_NO_WINDOW
    } else if attached || read_only {
        0
    } else {
        CREATE_NEW_CONSOLE
    };
    match launch(&args, flags) {
        Ok(code) => process::exit(code),
        Err(error) => {
            let text = format!("WinNow could not start.\n\n{error}");
            let _ = writeln!(io::stderr(), "{text}");
            if graphical || !attached {
                let text: Vec<_> = OsStr::new(&text).encode_wide().chain(Some(0)).collect();
                let title: Vec<_> = "WinNow".encode_utf16().chain(Some(0)).collect();
                // Both strings are null-terminated and live for the duration of the call.
                unsafe { MessageBoxW(0, text.as_ptr(), title.as_ptr(), MB_ICONERROR) };
            }
            process::exit(1);
        }
    }
}

fn is_arg(actual: &OsStr, expected: &str) -> bool {
    actual
        .to_str()
        .is_some_and(|arg| arg.eq_ignore_ascii_case(expected))
}

fn launch(args: &[OsString], flags: u32) -> io::Result<i32> {
    let executable = env::current_exe()?;
    let directory = executable
        .parent()
        .ok_or_else(|| io::Error::other("The launcher directory could not be located."))?;
    let app = directory.join("app");
    let script = app.join("Winnow.ps1");
    if !script.is_file() {
        return Err(io::Error::new(
            io::ErrorKind::NotFound,
            "The app folder is missing. Reinstall WinNow to restore it.",
        ));
    }

    let powershell = system_directory()?.join(r"WindowsPowerShell\v1.0\powershell.exe");
    let status = Command::new(powershell)
        .current_dir(app)
        .env("WINNOW_LAUNCHER_PID", process::id().to_string())
        .args(["-NoProfile", "-ExecutionPolicy", "Bypass", "-File"])
        .arg(script)
        .args(args)
        .creation_flags(flags)
        .status()?;
    Ok(status.code().unwrap_or(1))
}

fn system_directory() -> io::Result<PathBuf> {
    let mut path = vec![0; 32_768];
    // The buffer is writable and its capacity is passed to Windows.
    let length = unsafe { GetSystemDirectoryW(path.as_mut_ptr(), path.len() as u32) } as usize;
    if length == 0 {
        return Err(io::Error::last_os_error());
    }
    if length >= path.len() {
        return Err(io::Error::other(
            "The Windows system directory path is too long.",
        ));
    }
    Ok(PathBuf::from(OsString::from_wide(&path[..length])))
}
