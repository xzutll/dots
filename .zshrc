# Oh My Zsh
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="robbyrussell"
plugins=(git)

# CUDA
if [ -d /opt/cuda ]; then
  export CUDAToolkit_ROOT=/opt/cuda
  export PATH=/opt/cuda/bin:$PATH
fi

if [ -f "$ZSH/oh-my-zsh.sh" ]; then
  source "$ZSH/oh-my-zsh.sh"
fi

export PATH="$HOME/.local/bin:$PATH"

# LM Studio CLI (lms)
if [ -d "$HOME/.lmstudio/bin" ]; then
  export PATH="$PATH:$HOME/.lmstudio/bin"
fi
