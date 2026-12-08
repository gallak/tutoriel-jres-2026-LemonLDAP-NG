#!/bin/bash
LOGFILE=/tmp/$0.log
# clean 

echo " *** Nettoyage des conteneurs déja présent ***"                  |tee -a $LOGFILE
docker compose down -v 							> $LOGFILE   2>&1
sudo rm -rf ./data 							>> $LOGFILE   2>&1
# pour accéeder au port 80/443
echo " *** Autoriser d'accès aux ports privilégié ***"                  |tee -a $LOGFILE
sudo setcap cap_net_bind_service=ep $(which rootlesskit) 		>> $LOGFILE   2>&1
sudo systemctl --user restart docker 					>> $LOGFILE   2>&1

echo " *** Génération des images docker *** " 				|tee -a $LOGFILE
cd dockers/fd-ldap
echo " ** Construction du container docker-fd-ldap **" 			|tee -a $LOGFILE
docker build -t docker-fd-ldap:demo .  					>> $LOGFILE  2>&1
echo " ** Construction du container docker-test-sp **" 			|tee -a $LOGFILE
cd ../test-sp
docker build -t docker-test-sp:demo .  					>> $LOGFILE 2>&1
cd ..

echo " *** Création des volumes persistents *** " 			|tee -a $LOGFILE
mkdir -p ./data/{traefik,lemonldap,test-sp}
mkdir -p ./data/traefik/{certs,dynamic}

echo " *** Création des certificats autosignés *** " 			|tee -a $LOGFILE
openssl req -x509 -nodes -days 365 -newkey rsa:2048   -keyout ./data/traefik/certs/local.key -out ./data/traefik/certs/local.crt   -subj "/CN=*.jres.tuto"   >> $LOGFILE 2>&1

echo " *** Démarrage des conteneurs docker *** " 			|tee -a $LOGFILE
docker compose up

echo " *** Paramètrage Conteneur *** " 					|tee -a $LOGFILE
cd ../steps
echo " ** LemonLDAP::NG - installation certificats ** " 		|tee -a $LOGFILE
docker exec -ti lemonldap apt install ssl-cert  			>> $LOGFILE	 2>&1
echo " ** LemonLDAP::NG - copie des fichiers de configuration nginx ** " |tee -a $LOGFILE
for l in `ls -1 1-conf-lemonldap/*.conf`; do docker cp $l lemonldap:/etc/nginx/sites-enabled/  >> $LOGFILE  2>&1 ; done
echo " ** LemonLDAP::NG - paramètrage du portail ** " 			|tee -a $LOGFILE
docker cp ./1-conf-lemonldap/set-tls.yml lemonldap:/tmp/set-tls.yml  	>> $LOGFILE  2>&1
docker exec -ti lemonldap /usr/share/lemonldap-ng/bin/lemonldap-ng-cli -yes 1 merge /tmp/set-tls.yml   >> $LOGFILE  2>&1
docker exec -ti lemonldap /etc/init.d/nginx restart			>> $LOGFILE  2>&1

echo " ** IDM - injection des données par web service **" 		|tee -a $LOGFILE
URL="https://comptes.jres.tuto/fusiondirectory/rest.php/v1"
CURL_OPT="-s -k"

TOKEN=`curl $CURL_OPT --request POST   --url $URL/login   --header 'Content-Type: application/json'   -d @1-alimentation-idm/login.json | tr -d "\""`
echo " * IDM - injection structures supann * " 				|tee -a $LOGFILE
for json in `ls 1-alimentation-idm/supann*.json`
do
  curl $CURL_OPT --request POST --url $URL/objects/entite -d @$json --header "Session-Token: $TOKEN" --header 'Content-Type: application/json' |jq  >> $LOGFILE  2>&1
done

echo " * IDM - injection groupes * " 					|tee -a $LOGFILE
for json in `ls 1-alimentation-idm/group_*.json`
do
  curl $CURL_OPT --request POST --url $URL/objects/ogroup -d @$json --header "Session-Token: $TOKEN" --header 'Content-Type: application/json' |jq  >> $LOGFILE  2>&1
done
echo " * IDM - injection comptes * " 					|tee -a $LOGFILE
for json in `ls 1-alimentation-idm/user_*.json`
do
  curl $CURL_OPT --request POST --url $URL/objects/user -d @$json --header "Session-Token: $TOKEN" --header 'Content-Type: application/json' |jq  >> $LOGFILE  2>&1
done

echo " ** Test-sp - copie des fichiers de configuration  **" 		|tee -a $LOGFILE
docker cp ./3-ajout-sp/test-sp.conf test-sp:/etc/apache2/sites-enabled/ >> $LOGFILE  2>&1
echo " ** Test-sp - Paramètrage du portail ** " 			|tee -a $LOGFILE
docker exec -ti test-sp a2enmod ssl 					>> $LOGFILE  2>&1
docker exec -ti test-sp service apache2 restart  			>> $LOGFILE  2>&1




echo " *** Action manuel : Modification du fichier /etc/hosts ***"                      |tee -a $LOGFILE
echo " ** Rajouter :"
echo " ** 127.0.0.1 mailpit.jres.tuto traefik.jres.tuto test-sp.jres.tuto comptes.jres.tuto auth.jres.tuto manager.jres.tuto"
