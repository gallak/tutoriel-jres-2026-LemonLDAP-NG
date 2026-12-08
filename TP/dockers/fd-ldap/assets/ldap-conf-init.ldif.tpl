dn: ou=fusiondirectory,$LDAP_ROOT
objectClass: organizationalUnit
ou: fusiondirectory

dn: cn=config,ou=fusiondirectory,$LDAP_ROOT
fdLanguage: fr_FR
fdTheme: breezy
fdTimezone: America/New_York
fusionConfigMd5: a5d39e20b4f411bd2a3303bced5fcba9
fdLdapSizeLimit: 200
fdModificationDetectionAttribute: entryCSN
fdLogging: TRUE
fdSchemaCheck: TRUE
fdWildcardForeignKeys: TRUE
fdPasswordAllowedHashes: clear
fdPasswordAllowedHashes: crypt/blowfish
fdPasswordAllowedHashes: crypt/enhanced-des
fdPasswordAllowedHashes: crypt/md5
fdPasswordAllowedHashes: crypt/sha-256
fdPasswordAllowedHashes: crypt/sha-512
fdPasswordAllowedHashes: crypt/standard-des
fdPasswordAllowedHashes: empty
fdPasswordAllowedHashes: md5
fdPasswordAllowedHashes: sasl
fdPasswordAllowedHashes: sha
fdPasswordAllowedHashes: smd5
fdPasswordAllowedHashes: ssha
fdPasswordAllowedHashes: ssha512
fdPasswordDefaultHash: ssha
fdForcePasswordDefaultHash: FALSE
fdHandleExpiredAccounts: FALSE
fdLoginAttribute: uid
fdForceSSL: FALSE
fdWarnSSL: TRUE
fdSessionLifeTime: 1800
fdLoginMethod: LoginPost
fdHttpHeaderAuthHeaderName: AUTH_USER
fdSslKeyPath: /etc/ssl/private/fd.key
fdSslCertPath: /etc/ssl/certs/fd.cert
fdSslCaCertPath: /etc/ssl/certs/ca.cert
fdCasServerCaCertPath: /etc/ssl/certs/ca.cert
fdCasHost: localhost
fdCasPort: 443
fdCasContext: /cas
fdCasVerbose: FALSE
fdCasLibraryBool: FALSE
fdAccountPrimaryAttribute: uid
fdCnPattern: %givenName% %sn%
fdGivenNameRequired: TRUE
fdUserRDN: ou=people
fdAclRoleRDN: ou=aclroles
fdRestrictRoleMembers: FALSE
fdSplitPostalAddress: FALSE
fdMaxAvatarSize: 200
fdDisplayErrors: FALSE
fdLdapStats: FALSE
fdDebugLevel: 0
fdDebugLogging: FALSE
fdListSummary: TRUE
fdAclTabOnObjects: FALSE
fdAclTargetFilterLimit: 100
cn: config
fdDisplayHookOutput: FALSE
fdOGroupRDN: ou=groups
fdForceSaslPasswordAsk: FALSE
fdMailTemplateRDN: ou=mailTemplate
fdPasswordRecoveryActivated: FALSE
fdPasswordRecoveryEmail: to.be@chang.ed
fdPasswordRecoveryValidity: 10
fdPasswordRecoverySalt: SomethingSecretAndVeryLong
fdPasswordRecoveryUseAlternate: FALSE
fdPasswordRecoveryLoginAttribute: uid
fdPasswordRecoveryMailSubject:: W0Z1c2lvbkRpcmVjdG9yeV0gTGllbiBkZSByw6lpbml0
 aWFsaXNhdGlvbiBkdSBtb3QgZGUgcGFzc2U=
fdPasswordRecoveryMailBody:: Qm9uam91ciwKClZvaWNpIHZvcyBpbmZvcm1hdGlvbnMgOgo
 tIElkZW50aWZpYW504oCvOiAlcwotIExpZW7igK86ICVzCgpDZSBsaWVuIGVzdCBzZXVsZW1lbn
 QgdmFsaWRlIHBlbmRhbnQgMTAgbWludXRlcw==
fdPasswordRecoveryMail2Subject:: W0Z1c2lvbkRpcmVjdG9yeV0gUsOpaW5pdGlhbGlzYXR
 pb24gZHUgbW90IGRlIHBhc3NlIHLDqXVzc2ll4oCvIQ==
fdPasswordRecoveryMail2Body:: Qm9uam91ciwKClZvdHJlIG1vdCBkZSBwYXNzZSBhIMOpdM
 OpIGNoYW5nw6kuIApWb3RyZSBpZGVudGlmaWFudCBkZSBjb25uZXhpb24gZXN0IHRvdWpvdXJzI
 CVzLg==
fdTasksRDN: ou=tasks
objectClass: fusionDirectoryConf
objectClass: fusionDirectoryPluginsConf
objectClass: fdMailTemplateConf
objectClass: fdPasswordRecoveryConf
objectClass: fdTasksConf
fdEnableSnapshots: TRUE
fdEnableAutomaticSnapshots: FALSE
fdSnapshotBase: ou=snapshots,$LDAP_ROOT
fdStrictNamingRules: FALSE

dn: ou=locks,ou=fusiondirectory,$LDAP_ROOT
objectClass: organizationalUnit
ou: locks

dn: ou=recovery,ou=fusiondirectory,$LDAP_ROOT
objectClass: organizationalUnit
ou: recovery

dn: ou=people,$LDAP_ROOT
ou: people
objectClass: organizationalUnit

dn: uid=$FD_ADMIN_LOGIN,ou=people,$LDAP_ROOT
cn: System Administrator
givenName: System
sn: Administrator
uid: $FD_ADMIN_LOGIN
objectClass: person
objectClass: organizationalPerson
objectClass: inetOrgPerson
userPassword:: $FD_ADMIN_PASS

dn: ou=aclroles,$LDAP_ROOT
ou: aclroles
objectClass: organizationalUnit

dn: cn=admin,ou=aclroles,$LDAP_ROOT
cn: admin
objectClass: gosaRole
gosaAclTemplate: 0:all;cmdrw

dn: ou=groups,$LDAP_ROOT
ou: groups
objectClass: organizationalUnit

