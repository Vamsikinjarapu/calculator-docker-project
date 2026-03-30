FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt update && apt install -y \
    gnome-calculator \
    xdotool \
    xvfb \
    imagemagick \
    dbus-x11 \
    && apt clean

WORKDIR /app

COPY test.sh .

RUN chmod +x test.sh

CMD ["./test.sh"]

