#!/bin/bash

LOGFILE=/tmp/$0.log
cd steps
echo " *** Lemonldap  - Intégration de l'IDP sur la Fédération Education Recherche de TEST*** "	|tee -a $LOGFILE
echo " ** Lemonldap - Récupération des métadonnées des SPs de la FER et dépot sur le portail ** "	|tee -a $LOGFILE
docker exec -ti lemonldap mkdir /etc/lemonldap-ng/metadata/ >> $LOGFILE  2>&1
docker exec -ti lemonldap /usr/share/lemonldap-ng/bin/downloadSamlMetadata -m https://pub.federation.renater.fr/metadata/test/sps.xml -o /etc/lemonldap-ng/metadata/fed-test-sps.xml >> $LOGFILE  2>&1

echo " ** Lemonldap - déclaration des fichiers de métadonnées de SP à charger à la volée **" |tee -a $LOGFILE
docker exec -ti lemonldap  /usr/share/lemonldap-ng/bin/lemonldap-ng-cli -yes 1 set samlFederationFiles /etc/lemonldap-ng/metadata/fed-test-sps.xml  			>> $LOGFILE  2>&1
echo " ** lemonLDAP - récuperation du fichier de métadonnée de l'IDP pour la déclaration sur le guichet de la FER **" |tee -a $LOGFILE
curl -k https://auth.jres.tuto/saml/metadata/idp -o /tmp/auth.jres.tuto.xml  >> $LOGFILE  2>&1

echo " ** Lemonldap - Déclaration des paramètrages  par défaut pour la FER de test ** "	|tee -a $LOGFILE
docker cp 4-ajout-idp-federation/add-federation.yml lemonldap:/tmp/add-federation.yml >> $LOGFILE 2>&1
docker exec -ti lemonldap  /usr/share/lemonldap-ng/bin/lemonldap-ng-cli -yes 1 merge /tmp/add-federation.yml >> $LOGFILE 2>&1
#read
echo " ** Lemonldap - Déclaration d'un paramètrage dédié pour un SP de la FER ** "	|tee -a $LOGFILE

#docker cp 4-ajout-idp-federation/add-exception.yml lemonldap:/tmp/add-exception.yml	>> $LOGFILE  2>&1
#docker exec -ti lemonldap  /usr/share/lemonldap-ng/bin/lemonldap-ng-cli -yes 1 merge /tmp/add-exception.yml	>> $LOGFILE  2>&1

echo "*** Guichet FER - action manuelle : déclaration du l'IDP  dans la FER **" |tee -a $LOGFILE
echo "*** Guichet FER - action manuelle : Attendre la propagation sur https://test-sp.federation.renater.fr **" |tee -a $LOGFILE

