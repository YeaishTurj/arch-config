#
# ~/.bashrc
#

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

alias ls='ls --color=auto'
alias grep='grep --color=auto'
PS1='[\u@\h \W]\$ '

# Custom Aliases
alias psc="docker compose exec postgres psql -U postgres -d cinemaseat"

# User Binaries & PATH
export PATH="$HOME/.local/bin:$PATH"

# Java & Maven Environment (if installed)
if [ -d "$HOME/.local/share/jvm/jdk-17.0.21+9" ]; then
    export JAVA_HOME="$HOME/.local/share/jvm/jdk-17.0.21+9"
    export PATH="$JAVA_HOME/bin:$PATH"
fi
if [ -d "$HOME/.local/share/maven/apache-maven-3.9.9/bin" ]; then
    export PATH="$HOME/.local/share/maven/apache-maven-3.9.9/bin:$PATH"
fi
if [ -d "$HOME/.local/share/npm/bin" ]; then
    export PATH="$HOME/.local/share/npm/bin:$PATH"
fi
