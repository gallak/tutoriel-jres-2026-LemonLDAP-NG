<?php

	require_once("/usr/share/php/smarty4/Smarty.class.php");
	$smarty = new Smarty();
	$smarty->template_dir	= './templates/';
	$smarty->compile_dir	= './templates/templates_c/';
	$smarty->config_dir	= './templates/configs/';
	$smarty->cache_dir	= './templates/cache/';


	//$technical_infos=array("remote_user","auth_type","ASSERTION_ID","NAME_ID","acr");
	$dictionnary=yaml_parse_file("attributes-multi.yml");

	$blacklist=array("name_id_0","assertion_id_0","eduPersonPrincipalName_0");
	$smarty->assign("technical_infos",$technical_infos);


	$global_config=array(
		"Mellon" => array(
			"type" => "SAML",
			"separator" => "\|",
			"prefix" => "MELLON_",
			"technical_fields" => array("remote_user","auth_type","ASSERTION_ID","NAME_ID"),
			),
		"openid-connect" =>  array(
                        "type" => "OIDC",
                        "separator" => "\|",
                        "prefix" => "OIDC_",
			"technical_fields" => array("acr","at_hash","auth_time","azp","exp","iat","iss","nonce","sid","aud","access_token","access_token_expires")
                        ),
		"Cas" => array(
                        "type" => "CAS",
                        "separator" => "\|",
                        "prefix" => "CAS_",
                        "technical_fields" => array()
                        ),
		);


	$allValues=array();
	//auth
	if ( $_SERVER['AUTH_TYPE'] == null ){
		$auth_system = "Cas";
	}else{
		$auth_system=$_SERVER['AUTH_TYPE'];
	}
	$multivalue_separator=$global_config[$auth_system]['separator'];
	//prefix
	$prefix=$global_config[$auth_system]['prefix'];
        $smarty->assign("dictionnary",$dictionnary);
	$smarty->assign("technical_infos",$global_config[$auth_system]['technical_fields']);


	$headers = apache_request_headers();


	foreach ($headers as $key=>$value) {
	if ( $value) {
	        if ( preg_match("/".$prefix."/", $key) ) {
			$clean_key=preg_replace("/".$prefix."/i","",$key);
			if (!in_array($clean_key, $blacklist)){
				$allValues[$clean_key]=preg_split("/".$multivalue_separator."/",$value);
			}

	          }else{
			if (in_array($key,$global_config[$auth_system]['technical_fields'])){
				$allValues[$key]=preg_split("/".$multivalue_separator."/",$value);
			}
	  	}
  		}
	}
	ksort($allValues);
	$smarty->assign("allValues",$allValues);
	$smarty->display("main.tpl");

?>

