FROM debian:bullseye-slim

ENV DEBIAN_FRONTEND=noninteractive

RUN sed -i s/deb\.debian\.org/archive\.debian\.org/g /etc/apt/sources.list

# Preparation terrain
RUN apt-get update && apt-get dist-upgrade -y && apt-get install --no-install-recommends -y postfix apt-transport-https ca-certificates jq locales rsyslog

# Preparation Depot
COPY ./assets/FD-archive-key /usr/share/keyrings/FD-archive-key
COPY ./assets/fusiondirectory-release.list /etc/apt/sources.list.d/

RUN apt-get update

# Installation ldap
RUN apt-get install --no-install-recommends -y slapd ldap-utils
RUN rm -rf /etc/ldap/slapd.d/* /var/lib/ldap/*
COPY ./assets/default-slapd /etc/default/slapd
COPY ./assets/syslog-slapd /etc/rsyslog.d/slapd.conf


# Installation Fusion de base
RUN apt-get install -y  fusiondirectory-tools fusiondirectory-schema fusiondirectory
RUN sed -i '/fr_FR.UTF-8/s/^# //g' /etc/locale.gen && locale-gen
COPY ./assets/tpl-fusiondirectory.conf /var/cache/fusiondirectory/template/fusiondirectory.conf

# Auto Install
RUN mkdir /root/auto-install/
COPY ./assets/ldap-conf-init.ldif.tpl  /root/auto-install/
COPY ./assets/fd-conf-init.conf.tpl /root/auto-install/
COPY ./assets/plugins.dict /root/auto-install/
COPY ./assets/tpl-apache.conf /root/auto-install/

EXPOSE 389 636 80 443

COPY ./script/start.sh /root/start.sh

ENTRYPOINT ["/root/start.sh"]
