FROM debian:bookworm-slim

ENV DEBIAN_FRONTEND=noninteractive

# Preparation terrain
RUN apt-get update && \
    apt-get dist-upgrade -y && \
    apt-get -y install nano apache2 libapache2-mod-php libapache2-mod-php smarty4 libapache2-mod-auth-mellon libapache2-mod-auth-openidc libapache2-mod-auth-cas php-yaml less curl

# Auto Install
RUN mkdir /root/auto-install/
COPY ./assets/html/test-sp /var/www/html/test-sp
COPY ./assets/apache /root/apache

EXPOSE 80 443

COPY ./script/start.sh /root/start.sh

VOLUME ["/etc/apache2"]

ENTRYPOINT ["/root/start.sh"]
