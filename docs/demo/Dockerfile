# A plain Linux user, for recording the video in the README. See README.md here.
FROM ghcr.io/charmbracelet/vhs
RUN apt-get update -qq && apt-get install -y -qq curl ca-certificates > /dev/null
RUN useradd -m -s /bin/bash sam && mkdir -p /home/sam/Downloads /home/sam/.local/bin
COPY holiday-photos.zip /home/sam/Downloads/
RUN printf 'PS1="\\[\\e[32m\\]sam@laptop\\[\\e[0m\\]:\\[\\e[34m\\]\\w\\[\\e[0m\\]$ "\nPATH=$HOME/.local/bin:$PATH\n' > /home/sam/.bashrc \
 && chown -R sam /home/sam
