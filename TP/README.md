# A propos
--------

Ces ressources permettent d'executer le tutoriel qui a été montré aux JRES 2026 à Tours


Pour récupérer ces ressources :
 
``git clone`` [``https://github.com/gallak/tutoriel-jres-2026-LemonLDAP-NG.git``](https://github.com/gallak/tutoriel-jres-2026-LemonLDAP-NG.git)

Pour toutes remarques: antoine.gallavardin(@)proton.me

# Préparation  - Déployer

> [!NOTE]
> Les commandes suivantes sont rassemblées dans un seul script : ``./0-install-demo.sh``

## Construction des images


``cd TP/dockers/fd-ldap``
``docker build -t docker-fd-ldap:demo .``

``cd ../test-sp``
``docker build -t docker-test-sp:demo .``


## Préparation


	mkdir -p ./data/{traefik,lemonldap,test-sp}
	mkdir -p ./data/traefik/{certs,dynamic}


## Création des certificats


	openssl req -x509 -nodes -days 365 -newkey rsa:2048   -keyout ./data/traefik/certs/local.key -out ./data/traefik/certs/local.crt   -subj "/CN=*.jres.tuto"


## Utilisation


Dans le fichier  de la VM hôte hosts

`127.0.0.1 test-sp.jres.tuto comptes.jres.tuto auth.jres.tuto manager.jres.tuto mailpit.jres.tuto`manager-api.jres.tuto

## Edition des valeurs d'environnement

``nano environnement``


### Lancement des instances de Demo


	cd ../..
	docker compose up -d

### Configuration de LemonLDAP::NG

	cd steps
	docker exec -ti lemonldap apt install ssl-cert
	for l in `ls -1 0-conf-lemonldap/*.conf`; do docker cp $l lemonldap:/etc/nginx/sites-enabled/; done
	Successfully copied 1.96kB (transferred 3.58kB) to lemonldap:/etc/nginx/sites-enabled/
	Successfully copied 642B (transferred 2.56kB) to lemonldap:/etc/nginx/sites-enabled/
	Successfully copied 2.02kB (transferred 3.58kB) to lemonldap:/etc/nginx/sites-enabled/
	Successfully copied 3.45kB (transferred 5.12kB) to lemonldap:/etc/nginx/sites-enabled/
	Successfully copied 5.03kB (transferred 6.66kB) to lemonldap:/etc/nginx/sites-enabled/

### Adaptation  lemonldap pour configuration SSL
	

	docker exec -ti lemonldap /etc/init.d/nginx restart
	docker cp ./0-conf-lemonldap/set-tls.yml lemonldap:/tmp/set-tls.ym
	docker exec -ti lemonldap /usr/share/lemonldap-ng/bin/lemonldap-ng-cli -yes 1 merge /tmp/set-tls.yml


### Composant test-sp


	docker cp ./3-ajout-sp/test-sp.conf test-sp:/etc/apache2/sites-enabled/
		docker exec -ti test-sp a2enmod ssl
	docker exec -ti test-sp service apache2 restart

## Première connexion

L'administrateur "dwho" peur se connecter sur <https://manager.jres.tuto> en passant par le portail <https://auth.jres.tuto>
# Le Tutoriel


## Les urls utilisées

* gestion des comptes : <https://comptes.jres.tuto>
* gestionaire SSO : <https://manager.jres.tuto>
* portail de connexion : <https://auth.jres.tuto>
* site de test : <https://test-sp.jres.tuto>
* portail de la messagerie : <https://mailpit.jres.tuto/mailpit>

## Configuration des IDP par protocoles - Etape 2 - Verser

### Ajouter un source d'identité LDAP

> [!NOTE]
> Les commandes suivantes sotn rassemblé dans un seul script : ``./1-set-ldap-support.sh``

#### Création d'un groupe local à LL::NG

En activant le backend LDAP on perdra l'acces à la console d'administration. Un groupe est créé ``sso-admin`` et qui contiendra les identifiants des administrateurs de la plateforme


> Variables » Groupes
  * sso-admin : ``$uid eq 'dwho' or $key_uid eq 'fd-admin'``

> Hôtes virtuels » auth.jres.tuto » Règles d'accès
  * ``inGroup("timelords")  par inGroup("sso-admin")``

> Hôtes virtuels » manager.jres.tuto » Règles d'accès
  * ``inGroup("timelords")  par inGroup("sso-admin")``

#### Paramètrage du backend LDAP

  * Choix du système d'authentification
 
> Paramètres généraux » Paramètres d'authentification » Module d'authentification : ``LDAP``

  * Choix du système d'identification

> Paramètres généraux » Paramètres d'authentification » Module d'utilisateurs : ``choisir LDAP``

  * Paramètre de connexion à l'annuaire LDAP
> Paramètres généraux » Paramètres d'authentification » Paramètres LDAP » Connexion

|||
|--|--|
| **hôte** |``ldap://ldap.jres.tuto``|
| **base de recherche** | ``dc=jres,dc=tuto``|
| **Compte de connexion LDAP** | ``cn=admin,dc=jres,dc=tuto`` |
| **Mot de passe**  | `` ************``|

#### Paramètrage des groupes

LemonLDAP::NG sait intérrogé les groupes LDAP et les stockés dans une variable ``groups``

> Paramètres généraux » Paramètres d'authentification » Paramètres LDAP » Groupes

|||
|--|--|
| **base de recherche** |``dc=jres,dc=tuto``|
| **classe d'objet** | ``groupOfNames``|
| **attribut cible** | 	``member``|
| **attribut source utilisateur** | ``dn``|
| **attribut recherche** | ``cn``|


#### Mapping des attributs

Le mapping permet d'affecter les valeurs des attributs LDAP à une variable interne à LemonLDAP::NG ( ici préfixé par ``key_``)

> Paramètres généraux » Paramètres d'authentification » Paramètres LDAP » Variables exportées

  | Variable LemonLDAP::NG | Attribut |
  |:-----------------------|:---------|
  | key_cn | cn |
  | key_mail | mail |
  | key_sn | sn |
  | key_uid | uid |
  | key_givenName | givenName |
  | key_description | description |
  | key_supannEntiteAffectation | supannEntiteAffectation |


#### Test de la connexion

Le compte ``leia`` peut se connecter sur <https://auth.jres.tuto>

### Activation SAML

L'activation SAML passe par l'activation dans LemonLDAP::NG et la création des clés de signature et chiffrement

> Paramètres généraux » Modules fournisseur » SAML » Activation  : ``Activé``

> Service SAML 2 » Paramètres de sécurité » Signature : ``nouveau Certificat``

> Service SAML 2 » Paramètres de sécurité » Chiffrement:  ``nouveau certificat``

LemonLDAP::NG puvant être à la fois IDP et SP diffuse toutes ces métadonnées dans un seul fichier.
Cette méthode n'est pas supportée par la fédération qui ne souhaite QUE les métadonnées de l'IDP.
 
> Service SAML 2 » Avancé » Valeur de l'Entity ID en mode IDP : ``https://auth.jres.tuto/saml/metadata/idp``


Vérification de l'URL de service

	curl -k https://auth.jres.tuto/saml/metadata/idp

### Activation OIDC

L'activation OIDC passe par l'activation dans LemonLDAP::NG et la création des clés de signature et chiffrement

> Paramètres généraux » Modules fournisseur » OpenID Connect » Activation  : ``Activé``

> Service OpenID Connect » Sécurité » Clefs » Clefs de signature : ``nouveau certificat``

> Service OpenID Connect » Sécurité » Clefs » Clefs de chiffrement : ``nouveau certificat``


Une fois activé l'url de service peut être sollicitée : 

``curl -k``  [``https://auth.jres.tuto/.well-known/openid-configuration``](https://auth.jres.tuto/.well-known/openid-configuration) ``|jq``

## Raccorder une application - Boire

> [!NOTE]
> Les commandes suivantes sont rassemblées dans un seul script : ``./2-set-sp.sh``

### Configuration en  OIDC

#### Configuration du fournisseur de service (Relaying Party)

	docker cp ./3-ajout-sp/conf-auth-oidc.conf test-sp:/etc/apache2/conf.d/
	docker exec -ti test-sp a2enmod ssl auth_openidc
	docker exec -ti test-sp service apache2 restart

#### Clients OpenID Connect

Le RP est déclaré de la manière suivante : 

> Clients OpenID Connect » test-oidc » Basiques » ID client : ``test-sp``
> Clients OpenID Connect » test-oidc » Basiques » Secret client : ``ChutCestUnSecret``
> Clients OpenID Connect » test-oidc » Basiques » Adresses de redirection autorisées pour la connexion : ``https://test-sp.jres.tuto/oidc/redirect_uri``

Des attributs peuvent transmis : 
 
> OpenID Connect Relying Parties » test-oidc » Exported attributes (claims)

   | Claim | Variable | Type   | Tableau     |
   |:------|:---------|:-------|:------------|
   | email | key_mail | Chaîne | Automatique |
   | groups | groups | Chaîne | Automatique |
   | name  | key_cn | Chaîne | Automatique |
   | preferred_username | key_uid | Chaîne | Automatique |
   | sn | key_sn | Chaîne | Automatique |
   | description | key_description | Chaîne | Automatique |
   | givenName | key_givenName | Chaîne | Automatique |
   | supannEntiteAffectation | key_supannEntiteAffectation | Chaîne | Automatique |

En OIDC des ensembles d'attributs peuvent être regroupés en 'lot' : les scopes


> Clients OpenID Connect » test-oidc » Options » Scope » Contenu des scopes

   | Clés | Valeurs |
   |:-----|:--------|
   | authn_info | groups sn description givenName supannEntiteAffectation |


#### Test de l'application en OIDC

Se connecter sur <https://test-sp.jres.tuto/oidc> avec le compte ``r2d2``


### Configuration en  SAML

#### Configuration coté SP

  * Génération des métadonnées

``docker exec -ti -w /etc/apache2/saml test-sp  mellon_create_metadata`` [``https://test-sp.jres.tuto/saml``](https://test-sp.jres.tuto/saml) [``https://test-sp.jres.tuto/saml/mellon``](https://test-sp.jres.tuto/saml/mellon)
``Output files:``
``Private key:               https_test_sp.jres.tuto_saml.key``
``Certificate:               https_test_sp.jres.tuto_saml.cert``
``Metadata:                  https_test_sp.jres.tuto_saml.xml``

``Host:                      test-sp.jres.tuto``

``Endpoints:``
``SingleLogoutService:``       [``https://test-sp.jres.tuto/saml/mellon/logout``](https://test-sp.jres.tuto/saml/mellon/logout)
``AssertionConsumerService:``  [``https://test-sp.jres.tuto/saml/mellon/postResponse``](https://test-sp.jres.tuto/saml/mellon/postResponse)


  * Récupération des métadonnés de l'IDP

``docker exec -ti -w /etc/apache2/saml test-sp  curl -k`` [``https://auth.jres.tuto/saml/metadata/idp``](https://auth.jres.tuto/saml/metadata/idp) ``-o auth.jres.tuto.xml``


  * Configuration du fournisseur de service de test


``docker cp ./3-ajout-sp/conf-auth-saml.conf test-sp:/etc/apache2/conf.d/``
``docker exec -ti test-sp a2enmod auth_mellon``
``docker exec -ti test-sp service apache	2 restart``


 * Vérification du chargement du module par la recupération des métadonnées


``curl -k`` [``https://test-sp.jres.tuto/saml/mellon/metadata``](https://test-sp.jres.tuto/saml/mellon/metadata) ``-o /tmp/metadata.xml``


#### Fournisseurs de service SAML


  Fournisseurs de service SAML » test-saml » Metadonnées :
` /tmp/metadata.xml`

  Fournisseurs de service SAML » test-saml » Attributs exportés :


| Variable | Nom | Nom alternatif | Obligatoire | Format |
|:-------|:----------|:--------|:-------------|:--------|
| groups | urn:oid:1.3.6.1.4.1.5923.1.1.1.1 | eduPersonAffiliation | Désactivé |  |
| key_cn | urn:oid:2.5.4.3 | cn | Désactivé |  |
| key_mail | urn:oid:0.9.2342.19200300.100.1.3| mail | Désactivé |  |
| key_sn | urn:oid:2.5.4.10 | sn | Désactivé |  |
| key_description | urn:oid:2.5.4.13 | description | Désactivé | |
| key_givenName | urn:oid:2.5.4.42 | givenName | Désactivé | |
| key_uid | urn:oid: 0.9.2342.19200300.100.1.1 | uid | Désactivé | |
| key_supannEntiteAffectation | urn:oid:1.3.6.1.4.1.7135.1.2.1.8 | supannEntiteAffectation | Désactivé | |


#### Test de l'application SAML

Se connecter sur <https://test-sp.jres.tuto/saml> avec le compte ``luke``
Verifier le Single Sign On sur <https://test-sp.jres.tuto/oidc>


### Déclarer le fournisseur dans la Fédération Education Recherche

> [!NOTE]
> Les commandes suivantes sont rassemblés dans un seul script : ``./3-set-fed.sh``


#### Déclaration la fédération de test sur l'IDP

  * Déclaration du fichier des fournisseurs de service

``docker exec -ti lemonldap  /usr/share/lemonldap-ng/bin/lemonldap-ng-cli -yes 1 set samlFederationFiles``  [``/etc/lemonldap-ng/metadata/fed-test-sps.xml``](file:///etc/lemonldap-ng/metadata/fed-test-sps.xml)
``docker exec -ti lemonldap mkdir`` [``/etc/lemonldap-ng/metadata/``](file:///etc/lemonldap-ng/metadata)

  * Récupérer des metadonnées depuis le site de RENATER

``docker exec -ti lemonldap /usr/share/lemonldap-ng/bin/downloadSamlMetadata -m`` [``https://pub.federation.renater.fr/metadata/test/sps.xml``](https://pub.federation.renater.fr/metadata/test/sps.xml) ``-o /etc/lemonldap-ng/metadata/fed-test-sps.xml``

#### Déclaration du fournisseur d'identité sur RENATER

* Configuration du fournisseur d'identité sur le Fédération Education Recherche via le guichet <https://registry.federation.renater.fr>

  * Récupération des métadonnées de l'idp

``curl -k`` [``https://auth.jres.tuto/saml/metadata/idp``](https://auth.jres.tuto/saml/metadata/idp) ``-o /tmp/auth.jres.tuto.xml``

  * Inscription sur le guichet de la fédération en ajoutant un IDP

|||
|--|--|
| **nom** | ``IDP test jres 2026`` |
| **description** | ``IDP de test LemonLDAP NG pour tuto JRES 2026`` |
| **Contact Technique** | ``Antoine Gallavardin / antoine.gallavardin@inrae.fr`` |
| **Information technique** | uploader le fichier auth.jres.tuto.xml |
| **scope** | ``jres.tuto`` |

Il est nécessaire d'attendre la propagation des métadonnées de la fédération de test TEST (rafraîchissement toutes les 30 minutes ) 

#### Test de connexion

Tester l'accès sur <https://test-sp.federation.renater.fr> avec le compte  ``leia``

## Sécuriser l'accès  - Etape 4 - Savourer


### Mise en place d'une règle de connexion

Un critère d'accès est définit sur l'application ``test-oidc``. l'application ne sera accessible qu'aux comptes appartenant au groupe ``humain``

> Clients OpenID Connect » test-oidc » Options » Sécurité » Règle d'accès : ``inGroup("humain")``

### Test des accès
Tester sur l'application <https://test-sp.jres.tuto/oidc> avec les comptes 
  * ``leia``
  * ``r2d2``

### Ajouter une deuxième source d'authentification

#### Activation du module
  * activation du choix d'authentification pour l'authentification

> Paramètres généraux » Paramètres d'authentification » Module d'authentification  `` choix d'	authentification``
  * Vérification de la partie identification
Paramètres généraux » Paramètres d'authentification » Module d'utilisateurs : ``identique``

#### Définition des sources

2 sources sont déclarées :
  * LDAP : qui utilise l'annuaire LDAP prédédament paramètré
  * DEMO : qui utilise le backend utilisateur de démonstration

> Paramètres généraux » Paramètres d'authentification » Paramètres des choix » Modules autorisés :

| titre  | Authentification | Utilisateurs |
|:-------|:-----------------|:-------------|
| 1_LDAP | LDAP             | LDAP         |
| 2_DEMO | demo             | demo         |

#### Test des sources

Tester sur https://test-sp.jres.tuto avec les paramètres suivants:

| Source |  Login   |
|:-------|:---------|
| LDAP   | ``dwho`` |
| LDAP   | ``r2d2`` |
| DEMO   | ``r2d2`` |

### Utiliser les seconds facteurs


  * Afficher l'option d'enr^lement de manière générale :

> Paramètres généraux » Seconds facteurs » Options globales » Afficher le lien du Gestionnaire

#### Activation du TOTP

##### Double facteur TOTP via authenticator
  * Activation

> Paramètres généraux » Seconds facteurs » TOTP » ``Activation``

  * Le faire apparaitre comme éligible à l'auto enregistrement par l'utilisateur

> Paramètres généraux » Seconds facteurs » TOTP » ``Auto-enregistrement``

  * Indiquer le niveau de contexte d'autorisation : 

> Paramètres généraux » Seconds facteurs » TOTP » Niveau d'authentification   :  ``4``

##### TOTP par mail

  * Activation
> Paramètres généraux » Seconds facteurs » Second facteur par mail
> Paramètres généraux » Seconds facteurs » Second facteur par mail » Activation : ``Activé``

  * Indiquer le niveau de contexte d'autorisation

> Paramètres généraux » Seconds facteurs » Second facteur par mail » Label : ``3``

  * Paramètrage envoi de mail :

    * Serveur de mail à contacter
> Paramètres généraux » Paramètres avancés » SMTP » Serveur : ``mailpit.jres.tuto``

    * Port du serveur de mail

> Paramètres généraux » Paramètres avancés » SMTP » Port : ``1025``

    * Champ de la session utilisateur contenant le mail 

> Paramètres généraux » Paramètres avancés » SMTP » Clef de session contenant l'adresse email : ``key_mail``

    * Test l'envoi de mail

Vérifier la reception du mail sur <https://mailpit.jres.tuto/mailpit>

#### Paramètrer les applications pour l'usage du double facteur

  * Spécification du contexte d'autorisation requis (valeur minimal) pour l'application ``test-saml``

> Fournisseurs de service OIDC » test-oidc » Options » Sécurité » Niveau d'authentification requis :  ``3``

> Fournisseurs de service SAML » test-saml » Options » Sécurité » Niveau d'authentification requis :  ``4``

#### Tests

  * Enrôlement d'un TOTP

Se connecter sur <https://auth.jres.tuto/2fregisters/totp>
Enroler un second facteur de type TOTP pour ``luke``

    * se connecter sur l'application <https://test-sp.jres.tuto/oidc> avec le compte ``leia``
    * se connecter sur l'application <https://test-sp.jres.tuto/saml> avec le compte ``leia``
    * se connecter sur l'application <https://test-sp.jres.tuto/oidc> avec le compte ``luke``
    * se connecter sur l'application <https://test-sp.jres.tuto/saml> avec le compte ``luke``


## Affiner le parcours utilisateur - Etape 5 - se resservir

### Configurer le portail utilisateur

#### Affichage des informations liés à la session

> Paramètres généraux » Portail » Menu » Modules

#### Affichage et création des menus

  * Paramètre de l'application test-oidc

> Paramètres généraux » Portail » Menu » Catégories et applications » Sample applications » ``Application Test 1``
 
|||
|-----|-----|
| **Nom** | ``Test OIDC`` |
| **Description** | ``visualisation des attributs en OIDC`` |
| **URI** | [``https://test-sp.jres.tuto/oidc``](https://test-sp.jres.tuto/oidc) |
| **Info-bulle** | ``Test en oidc`` |

  * Paramètre de l'application test-saml

> Paramètres généraux » Portail » Menu » Catégories et applications » Sample applications » ``Application Test 2``

|||
|-----|-----|
| **Nom** | ``Test SAML`` |
| **Description** | ``visualisation des attributs en SAML`` |
| **URI** | [``https://test-sp.jres.tuto/saml``](https://test-sp.jres.tuto/saml) |
| **Info-bulle** | ``Test en SAML`` |
| **Affichage de l'application** | ``Règle spécifique`` :  ``has2f('TOTP')``|

#### Test de visibilité

Visualisation des "tuiles" disponible sur : <https://auth.jres.tuto/> avec les comptes
  * dwho (source Demo)
  * luke (source LDAP)

### Communiquer via les notifications

#### Activation des notifications

* Activé les notifications et l'explorateur
 
> Paramètres généraux » Extensions » Notifications » Activation  : **activé**
> Paramètres généraux » Extensions » Notifications » Explorateur : **activé**

  * Création de Notifications

#### Création des notifications

Aller sur <https://manager.jres.tuto/notifications.html> et cliquer sur ``Créer``

  * notification notif-1

|||
|-----|-----|
| **identifiant** | ``allusers`` |
| **Reference** | ``notif-1`` |
| **Conditions** |  |
| **Contenu** | ``{`` |
|| ``"title": "bienvenue aux JRES",``|
||``"subtitle": "",``|
||``  "text": "Vous suivez le tuto long LemonLDAP::NG",``|
||  ``"check": [ "Oui j'y suis", "Oui j'ai (presque) tout suivi..." ]``|
||``}``|

  * notification notif-2

|||
|-----|-----|
| **identifiant** | ``allusers`` |
| **Reference** | ``notif-2`` |
| **Conditions** | ``inGroup("humain")`` |
| **Contenu** | ``{``
||  ``"title":    "Attention",``
||  ``"subtitle": "",``
||  ``"text":     "Quand l'IA nous depasse .... soyons vigilant !",``
||  ``"check": [ "Oui bien sur !" ]``
||``}``|

#### Test des notifications

Les tests : 
  * tester avec le compte leia
  * tester avec le compte r2d2

