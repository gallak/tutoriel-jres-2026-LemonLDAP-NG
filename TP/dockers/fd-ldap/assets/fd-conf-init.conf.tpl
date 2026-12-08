<?xml version=\"1.0\"?>
<conf>
  <!-- Main section **********************************************************
       The main section defines global settings, which might be overridden by
       each location definition inside.

       For more information about the configuration parameters, take a look at
       the FusionDirectory.conf(5) manual page.
  -->
  <main default=\"default\"
        logging=\"TRUE\"
        displayErrors=\"FALSE\"
        forceSSL=\"$FD_SSL\"
        templateCompileDirectory=\"/var/spool/fusiondirectory/\"
        debugLevel=\"0\"
    >

    <!-- Location definition -->
    <location name=\"default\"
    >
        <referral URI=\"$FD_LDAP_URI\" base=\"$LDAP_ROOT\"
                        adminDn=\"cn=admin,$LDAP_ROOT\"
                        adminPassword=\"$LDAP_ADMINPWD\" />
    </location>
  </main>
</conf>
