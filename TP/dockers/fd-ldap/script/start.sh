#!/bin/bash

export DEBIAN_FRONTEND=noninteractive

if [ -z "$URL" ] || [ -z "$CONF_DIR" ] || [ -z "$DB_DIR" ] || [ -z "$DEBUG_LEVEL" ]; then
    echo "Missing environment variable !"
    exit 1
fi


if [ -z "$(ls -A "$CONF_DIR")" ] || [ -z "$(ls -A "$DB_DIR")" ]; then
    if [ -z "$LDAP_ADMINPWD" ] || [ -z "$LDAP_DOMAIN" ] || [ -z "$LDAP_ORGANIZATION" ]; then
        echo "Missing environment variable for LDAP configuration !"
        exit 1
    fi


    echo -e "slapd slapd/root_password password $LDAP_ADMINPWD" | debconf-set-selections
    echo -e "slapd slapd/root_password_again password $LDAP_ADMINPWD" | debconf-set-selections
    echo -e "slapd slapd/internal/adminpw password $LDAP_ADMINPWD" | debconf-set-selections
    echo -e "slapd slapd/internal/generated_adminpw password $LDAP_ADMINPWD" | debconf-set-selections
    echo -e "slapd slapd/password2 password $LDAP_ADMINPWD" | debconf-set-selections
    echo -e "slapd slapd/password1 password $LDAP_ADMINPWD" | debconf-set-selections
    echo -e "slapd slapd/domain string $LDAP_DOMAIN" | debconf-set-selections
    echo -e "slapd shared/organization string $LDAP_ORGANIZATION" | debconf-set-selections
    echo -e "slapd slapd/backend string MDB" | debconf-set-selections
    echo -e "slapd slapd/purge_database boolean true" | debconf-set-selections
    echo -e "slapd slapd/move_old_database boolean true" | debconf-set-selections
    echo -e "slapd slapd/allow_ldap_v2 boolean false" | debconf-set-selections
    echo -e "slapd slapd/no_configuration boolean false" | debconf-set-selections

    echo "Reconfigure slapd"    
    dpkg-reconfigure slapd

fi
/etc/init.d/slapd restart


# install Fusion

if [ -z "$(ls -A "$FD_CONF")" ]
then
# Import schema de base Fusion
    fusiondirectory-schema-manager --insert-schema /etc/ldap/schema/fusiondirectory/core-fd.schema
    fusiondirectory-schema-manager --insert-schema /etc/ldap/schema/fusiondirectory/core-fd-conf.schema
    fusiondirectory-schema-manager --insert-schema /etc/ldap/schema/fusiondirectory/ldapns.schema
    fusiondirectory-schema-manager --insert-schema /etc/ldap/schema/fusiondirectory/template-fd.schema
fi


# import LDIF de base
if [ "$FD_AUTO_INSTALL" == "YES" ]
then

  eval "echo -e \"$(cat /root/auto-install/ldap-conf-init.ldif.tpl)\"" > /root/auto-install/ldap-conf-init.ldif
  echo "ldapadd -x -h $FD_LDAP_URI -D cn=admin,$LDAP_ROOT -w $LDAP_ADMINPWD -f  /root/auto-install/ldap-conf-init.ldif"
  ldapadd -x -H $FD_LDAP_URI -D cn=admin,$LDAP_ROOT -w $LDAP_ADMINPWD -f  /root/auto-install/ldap-conf-init.ldif
  eval "echo -e \"$(cat /root/auto-install/fd-conf-init.conf.tpl)\"" > $FD_CONF

  fusiondirectory-configuration-manager --check-config --yes
  fusiondirectory-configuration-manager --check-ldap --yes
  fusiondirectory-configuration-manager --check-directories --yes

  eval "echo -e \"$(cat /root/auto-install/tpl-apache.conf)\"" > /etc/apache2/sites-available/$FD_HOSTNAME.conf

fi

for plugin in $FD_PLUGINS
do
    data=`grep ^$plugin /root/auto-install/plugins.dict`
    pname=`echo $data | awk -F ";" '{print $1}'`
    ptype=`echo $data | awk -F ";" '{print $2}'`
    ppackage=`echo $data | awk -F ";" '{print $3}' | tr "|" " "`
    pschema=`echo $data | awk -F ";" '{print $4}' | tr "|" " "`
    if [ "$ptype" == "apt" ]
    then
       apt-get install -y $ppackage
    fi

    if [ ! -z "$pschema" ]
    then
      for schema in $pschema
      do
        echo " === installation des schema $schema ==="
        fusiondirectory-schema-manager --insert-schema /etc/ldap/schema/fusiondirectory/$schema
      done
    fi
    echo " === référencement du plugin $pname ==="
    fusiondirectory-plugins-manager --register-plugin /etc/fusiondirectory/yaml/$pname/description.yaml
done


# PARAMETRAGE APACHE

a2dissite 000-default
a2ensite $FD_HOSTNAME
a2enmod ssl


/etc/init.d/rsyslog restart
/etc/init.d/apache2 restart
tail -f /var/log/apache2/*.log


