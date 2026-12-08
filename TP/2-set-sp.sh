#!/bin/bash
LOGFILE=/tmp/$0.log
cd steps
echo " *** test-sp  - paramètrage SP OIDC *** "					| tee -a $LOGFILE
echo " ** test-sp : Ajout de la configuration apache_openidc ** "	        | tee -a $LOGFILE
docker cp ./3-ajout-sp/conf-auth-oidc.conf test-sp:/etc/apache2/conf.d/		>> $LOGFILE  2>&1
echo " ** test-sp : Activation de la configuration apache_opendidc ** "         | tee -a $LOGFILE
docker exec -ti test-sp a2enmod ssl auth_openidc				>> $LOGFILE  2>&1
docker exec -ti test-sp service apache2 restart					>> $LOGFILE  2>&1

echo " *** lemonldap : Ajout du RP ( Relaying Party) OIDC par API*** "		| tee -a $LOGFILE
curl -k -X POST -H "Accept: application/json" -H "Content-Type: application/json" "https://manager-api.jres.tuto/api/v1/providers/oidc/rp" -d @./3-ajout-sp/test-sp-oidc.json
echo " *** test-sp : paramètrage SP SAML *** "					| tee -a $LOGFILE
echo " ** test-sp : création des métadonnées du fournisseur de service ** "	| tee -a $LOGFILE
docker exec -ti -w /etc/apache2/saml test-sp  mellon_create_metadata https://test-sp.jres.tuto/saml  https://test-sp.jres.tuto/saml/mellon	>> $LOGFILE  2>&1
echo " ** test-sp : récupération des métadonnées de l'IDP sur le SP ** "	| tee -a $LOGFILE
docker exec -ti -w /etc/apache2/saml test-sp  curl -k https://auth.jres.tuto/saml/metadata/idp -o auth.jres.tuto.xml >> $LOGFILE  2>&1
echo " ** test-sp : Création de la configuration apache Mellon **"		| tee -a $LOGFILE
docker cp ./3-ajout-sp/conf-auth-saml.conf test-sp:/etc/apache2/conf.d/		>> $LOGFILE  2>&1
echo " ** test-sp : Activation de la configuration apache mod_mellon ** "         | tee -a $LOGFILE
docker exec -ti test-sp a2enmod auth_mellon					>> $LOGFILE  2>&1
docker exec -ti test-sp service apache2 restart					>> $LOGFILE  2>&1

echo " ** test-sp : Récupération des métadonnées du SP pour intégration dans l'IDP ** "	| tee -a $LOGFILE
curl -k https://test-sp.jres.tuto/saml/mellon/metadata -o /tmp/sp-metadata.xml  >> $LOGFILE  2>&1

echo " *** LemonLDAP::NG : Ajout du SP (Service Provider) SAML *** "		| tee -a $LOGFILE
echo " ** LemonLDAP::NG : création du ficheir d'import ** "
export METADATA=`jq -cn --rawfile MD /tmp/sp-metadata.xml '$MD'`
perl -p -e 's/METADATALEMON/$ENV{METADATA}/g' ./3-ajout-sp/test-sp-saml.json > /tmp/sp-saml-import.json
curl -k -X POST -H "Accept: application/json" -H "Content-Type: application/json" "https://manager-api.jres.tuto/api/v1/providers/saml/sp" -d @/tmp/sp-saml-import.json
echo " ** LemonLDAP::NG : Import du fichier de configuration ** "             | tee -a $LOGFILE

