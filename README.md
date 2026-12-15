# CloudPC Free

A browser-accessible Ubuntu 24.04 XFCE desktop for GitHub Codespaces, served through TigerVNC + noVNC.

## Features

- Ubuntu 24.04 Dev Container
- XFCE desktop and terminal
- TigerVNC with password authentication
- noVNC browser client on port `6080`
- Port forwarding configured as **private**
- 1280x800 default desktop resolution
- 4-core Codespaces machine request (subject to account quota and availability)

## Create a Codespace

1. Open the repository on GitHub.
2. Select **Code → Codespaces → Create codespace on main**.
3. If available, choose a 4-core machine. The `hostRequirements.cpus` setting requests 4 CPUs but does not grant or guarantee a particular plan, RAM size, or free quota.
4. Wait for the Dev Container to build and the desktop startup command to finish.
5. Open the **Ports** tab and open port `6080` in the browser.
6. Enter the temporary VNC password printed in the Codespace terminal.

The forwarded port is configured as **private**. Keep it private; do not change it to public.

## Security notes

- The VNC server binds to localhost inside the Codespace and requires VNC password authentication.
- noVNC is exposed only through the Codespaces private forwarded port.
- A random temporary password is generated on startup unless `VNC_PASSWORD` is set.
- VNC protocol authentication has legacy limitations. Treat this as a personal development lab, not a hardened multi-user remote desktop.
- Never put passwords or tokens in Git.

## Health check

In the Codespaces terminal:

```bash
bash scripts/health-check.sh
```

Useful logs:

```bash
tail -n 100 ~/.vnc/desktop.log
tail -n 100 ~/.vnc/websockify.log
```

## Persistence and limits

Files committed to Git remain in the repository. Uncommitted workspace data normally remains with the stopped Codespace, but Codespaces storage is not a backup; commit or export important work.

Compute, storage, idle timeout, machine sizes, and billing depend on the current GitHub plan and account settings. Check the official documentation before relying on free usage:

- https://docs.github.com/en/codespaces
- https://docs.github.com/en/billing/concepts/product-billing/github-codespaces

This is a development/lab environment, not a 24/7 production VPS.
