#!/usr/bin/env python3
import os
import shutil
import socket
import subprocess
import sys
import tempfile


def parse_wine_exe_map(env_val: str) -> list[tuple[int, str]]:
    entries = []
    if not env_val:
        return entries
    for entry in env_val.split("|"):
        if not entry or ":" not in entry:
            continue
        fd_str, path = entry.split(":", 1)
        if fd_str.isdigit() and path:
            entries.append((int(fd_str), path))
    return entries


def launch_receiver_via_tmp_socket(target_script: str) -> int:
    env_val = os.environ.get("WINE_EXE_FILE_MAP", "")
    entries = parse_wine_exe_map(env_val)

    # Create a secure temporary directory for the socket
    tmp_dir = tempfile.mkdtemp(prefix="wine_scm_")
    sock_path = os.path.join(tmp_dir, "fd_transfer.sock")

    try:
        server_sock = socket.socket(socket.AF_UNIX, socket.SOCK_SEQPACKET)
        server_sock.settimeout(10.0)  # Avoid hanging forever if child fails
        server_sock.bind(sock_path)
        server_sock.listen(1)

        child_env = os.environ.copy()
        child_env["SCM_SOCK_PATH"] = sock_path

        proc = subprocess.Popen(
            [
            #    sys.executable, 
                target_script]+ sys.argv[1:],
            env=child_env,
        )

        if entries:
            conn, _ = server_sock.accept()
            with conn:
                fds = [fd for fd, _ in entries]
                socket.send_fds(conn, [b"\x01"], fds)

        server_sock.close()
        return proc.wait()

    finally:
        shutil.rmtree(tmp_dir, ignore_errors=True)


if __name__ == "__main__":
    rc = launch_receiver_via_tmp_socket(os.environ.get("UMU_EXECUTABLE", "umu-run"))
    sys.exit(rc)

