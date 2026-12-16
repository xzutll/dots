export ZSH="$HOME/.oh-my-zsh"
export CUDAToolkit_ROOT=/opt/cuda
export PATH=/opt/cuda/bin:$PATH

ZSH_THEME="robbyrussell"

plugins=(git)

source $ZSH/oh-my-zsh.sh

export PATH="$HOME/.local/bin:$PATH"

export PATH="$PATH:/home/Zynkx/.lmstudio/bin"
