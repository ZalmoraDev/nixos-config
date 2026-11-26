#
# ~/.bash_profile
#

[[ -f ~/.bashrc ]] && . ~/.bashrc

# Export own bins to PATH
export PATH="$PATH:/home/sv/bin"

# Start ssh-agent if not already running
if [ -z "$SSH_AUTH_SOCK" ] ; then
    eval "$(ssh-agent -s)"
    # ssh-add ~/.ssh/helios-github

    # TODO: temp, old Arch system keys
    ssh-add ~/.ssh/sv-helios-github-zalmoradev
    ssh-add ~/.ssh/sv-helios-gitlab-zalmoradev
    ssh-add ~/.ssh/sv-helios-codeberg-zalmoradev

    ssh-add ~/.ssh/sv-helios-cs
    ssh-add ~/.ssh/sv-helios-hetzner
    ssh-add ~/.ssh/sv-helios-selene
fi

xrandr --output HDMI-A-1 --primary
numlockx on
