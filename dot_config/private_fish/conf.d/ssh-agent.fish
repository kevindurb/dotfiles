#! /usr/bin/env fish

# Over SSH the forwarded agent must win, and devpod forwards whatever SSH_AUTH_SOCK names.
if not set -q SSH_CONNECTION
    for sock in ~/Library/Containers/com.bitwarden.desktop/Data/.bitwarden-ssh-agent.sock \
            ~/.bitwarden-ssh-agent.sock \
            ~/.var/app/com.bitwarden.desktop/data/.bitwarden-ssh-agent.sock
        if test -S $sock
            set -gx SSH_AUTH_SOCK $sock
            break
        end
    end
end
