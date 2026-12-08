#!/bin/bash

if [ ! -z ${SP_DOMAIN+x} ]; then
    sed -i -e  "s/%SP_DOMAIN%/${SP_DOMAIN}/g" /root/apache/*.conf
    sed -i -e  "s/%PORTAL_HOSTNAME%/${PORTAL_HOSTNAME}/g" /root/apache/*.conf
    sed -i -e  "s/%SP_OIDC_SECRET_2FA%/${SP_OIDC_SECRET_2FA}/g" /root/apache/*.conf
    sed -i -e  "s/%SP_OIDC_SECRET%/${SP_OIDC_SECRET}/g" /root/apache/*.conf
    sed -i -e  "s/%SP_OIDC_ID_2FA%/${SP_OIDC_ID_2FA}/g" /root/apache/*.conf
    sed -i  -e "s/%SP_OIDC_ID%/${SP_OIDC_ID}/g" /root/apache/*.conf
fi

# configuration test-sp
SP_SITES=`ls -1 /root/apache/ | awk -F "." '{print $1}'`
SCHEME="http://"
for site in "test-sp"
do
  SP_SAML_URL=$(echo "$SCHEME$site.$SP_DOMAIN/saml" | sed 's/\//\\\//g')
  SP_OIDC_URL=$(echo "$SCHEME$site.$SP_DOMAIN/oidc" | sed 's/\//\\\//g')
  SP_CAS_URL=$(echo "$SCHEME$site.$SP_DOMAIN/cas" | sed 's/\//\\\//g')

  SP_SAML_PATH=$(echo "$SCHEME$site.$SP_DOMAIN/saml" |sed s#\/#_#g |sed s#:_##g | tr "-" "_")

  echo ${SP_SAML_URL} >> /tmp/toto
  echo ${SP_OIDC_URL} >> /tmp/toto
  echo ${SP_CAS_URL} >> /tmp/toto
  echo ${SP_SAML_PATH} >> /tmp/toto
#  echo "mellon_create_metadata $SCHEME$site.$SP_DOMAIN/saml $SCHEME$site.$SP_DOMAIN/saml/mellon" >> /tmp/toto


  sed -i -e "s/%SP_SAML_URL%/${SP_SAML_URL}/g" /root/apache/$site.conf
  sed -i -e  "s/%SP_OIDC_URL%/${SP_OIDC_URL}/g" /root/apache/$site.conf
  sed -i -e  "s/%SP_CAS_URL%/${SP_CAS_URL}/g" /root/apache/$site.conf
  sed -i -e  "s/%SP_SAML_PATH%/${SP_SAML_PATH}/g" /root/apache/$site.conf

done
# configuration SAML
mkdir -v -p /etc/apache2/saml
mkdir -v -p /etc/apache2/conf.d

echo 'ServerName 127.0.0.1' >> /etc/apache2/apache2.conf

ls -al /etc/apache2

#cd /etc/apache2/saml
#mellon_create_metadata $SCHEME$site.$SP_DOMAIN/saml $SCHEME$site.$SP_DOMAIN/saml/mellon




# config apache
chown -R www-data:www-data /var/www/html
cp /root/apache/test-sp.conf /etc/apache2/sites-available/

#cp /root/apache/cas.conf /etc/apache2/conf-available
#cp /root/apache/oidc.conf /etc/apache2/conf-available
#cp /root/apache/saml.conf /etc/apache2/conf-available
cp /root/apache/empty.conf /etc/apache2/conf.d/
a2enmod  php8.4 headers
a2dismod auth_cas auth_mellon auth_openidc
#auth_openidc auth_mellon auth_cas headers

a2dissite 000-default
a2ensite test-sp.conf

/etc/init.d/apache2 restart
tail -f /var/log/apache2/*.log


