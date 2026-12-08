#!/bin/bash

LOGFILE=/tmp/$0.log

echo " *** IDM - Ajout du support LDAP *** " |tee $LOGFILE
cd steps

echo " ** IDM - ajout de la source LDAP **" |tee -a $LOGFILE
echo " ** IDM - LDAP : copie du fichier d'import de configuration **" |tee -a $LOGFILE
docker cp ./2-ajout-ldap-source/ajout-source-ldap.yml lemonldap:/tmp/ajout-source-ldap.yml	>> $LOGFILE  2>&1
echo " ** IDM - LDAP : import du fichier via merge **" |tee -a $LOGFILE
docker exec -ti lemonldap /usr/share/lemonldap-ng/bin/lemonldap-ng-cli -yes 1 merge /tmp/ajout-source-ldap.yml	>> $LOGFILE  2>&1

echo " ** IDM - ajout des attributs à collecter **" |tee -a $LOGFILE 
echo " ** IDM - Attribut : copie du fichier d'import de configuration **" |tee -a $LOGFILE
docker cp ./2-ajout-ldap-source/ajout-attribut.yml lemonldap:/tmp/ajout-attribut.yml   >> $LOGFILE  2>&1
echo " ** IDM - Attribut : import du fichier via merge **" |tee -a $LOGFILE
docker exec -ti lemonldap /usr/share/lemonldap-ng/bin/lemonldap-ng-cli -yes 1 merge /tmp/ajout-attribut.yml   >> $LOGFILE  2>&1

echo " ** IDM - ajout d'un groupe admin **" |tee -a $LOGFILE
echo " ** IDM - Groupe admin : copie du fichier d'import de configuration **" |tee -a $LOGFILE
docker cp ./2-ajout-ldap-source/ajout-group-admin.yml lemonldap:/tmp/ajout-group-admin.yml    >> $LOGFILE  2>&1
echo " ** IDM - Groupe admin : import du fichier via merge **" |tee -a $LOGFILE
docker exec -ti lemonldap /usr/share/lemonldap-ng/bin/lemonldap-ng-cli -yes 1 merge /tmp/ajout-group-admin.yml   >> $LOGFILE  2>&1


echo " ** IDM - Correction ACL **" |tee -a $LOGFILE
echo " ** IDM - Correction ACL : copie du fichier d'import de configuration **" |tee -a $LOGFILE
docker cp ./2-ajout-ldap-source/correction-acl.yml lemonldap:/tmp/correction-acl.yml	   >> $LOGFILE  2>&1
echo " ** IDM - Correction ACL : Suppresion des vieilles ACLs **" |tee -a $LOGFILE
docker exec -ti lemonldap /usr/share/lemonldap-ng/bin/lemonldap-ng-cli -yes 1 delKey 'locationRules/auth.jres.tuto' '(?#checkUser)^/checkuser' >> $LOGFILE  2>&1
docker exec -ti lemonldap /usr/share/lemonldap-ng/bin/lemonldap-ng-cli -yes 1 delKey 'locationRules/manager.jres.tuto' '(?#Configuration)^/(.*?\\.(fcgi|psgi)/)?(manager\\.html|confs|prx/|$)' >> $LOGFILE  2>&1
docker exec -ti lemonldap /usr/share/lemonldap-ng/bin/lemonldap-ng-cli -yes 1 delKey 'locationRules/manager.jres.tuto' '(?#Notifications)/(.*?\\.(fcgi|psgi)/)?notifications' >> $LOGFILE  2>&1
docker exec -ti lemonldap /usr/share/lemonldap-ng/bin/lemonldap-ng-cli -yes 1 delKey 'locationRules/manager.jres.tuto' '(?#Sessions)/(.*?\\.(fcgi|psgi)/)?sessions' >> $LOGFILE  2>&1
docker exec -ti lemonldap /usr/share/lemonldap-ng/bin/lemonldap-ng-cli -yes 1 delKey 'locationRules/manager.jres.tuto' 'default' >> $LOGFILE  2>&1





echo " ** IDM - Correction ACL : import du fichier via merge **" |tee -a $LOGFILE
docker exec -ti lemonldap /usr/share/lemonldap-ng/bin/lemonldap-ng-cli -yes 1 merge /tmp/correction-acl.yml        >> $LOGFILE  2>&1
