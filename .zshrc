# Oh My Zsh
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="robbyrussell"
plugins=(git)

# CUDA
export CUDAToolkit_ROOT=/opt/cuda
export PATH=/opt/cuda/bin:$PATH

source $ZSH/oh-my-zsh.sh

export PATH="$HOME/.local/bin:$PATH"

# Added by LM Studio CLI (lms)
export PATH="$PATH:/home/Zynkx/.lmstudio/bin"
# End of LM Studio CLI section
