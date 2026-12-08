<html>
<head>
  <title>Attributs utilisateurs</title>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <link rel="stylesheet" href="https://maxcdn.bootstrapcdn.com/bootstrap/3.4.1/css/bootstrap.min.css">
  <script src="https://ajax.googleapis.com/ajax/libs/jquery/3.6.1/jquery.min.js"></script>
  <script src="https://maxcdn.bootstrapcdn.com/bootstrap/3.4.1/js/bootstrap.min.js"></script>
  <style type="text/css">
    .popover{
      max-width:70%;
    }
  </style>
  <script>
    $(document).ready(function(){
      $('[data-toggle="popover"]').popover();
    });
  </script>
</head>

	
	
	
<body>
<div class="container col-sm-12" >
  <div class="page-header text-center" >
    <h2>Interface d'affichage des attributs</h2>
    <p>Hello {$current_user}, Cette interface vous permet de consulter les attribut utilisateurs et techniques.</p>
    <a href="mellon/logout?ReturnTo=../../logout.html">Log out</a>
  </div>
  <h2>Valeurs Utilisateurs</h2>
  <div class="container col-sm-12">
  <table class="table table-striped table-sm">
    <thead class=thead-dark>
      <tr>
        <th>Attribut</th>
        <th>Valeur</th>
        <th>Détails de l'attribut</th>
      </tr>
    </thead>
    <tbody>
      {foreach from=$allValues key=k item=vs}
        {if ! $k|in_array:$technical_infos}
          <tr>
            <td>{$k}</td>
            <td>
              {foreach from=$vs item=v}
                {assign var="values" value=";"|explode:$v}
                {foreach from=$values item=value}
                  <span class="badge">{$value}</span>
                {/foreach}
              {/foreach}
            </td>
            <td>
              <div class="container">
                <a href="#{$k}" data-toggle="collapse"class="btn btn-success btn-{$dictionnary.$k.type}" ><span class="glyphicon glyphicon-{$dictionnary.$k.icon}"></span>  Description de {$k}</a>
                <div id="{$k}" class="collapse">
                        {include file='template.tpl' nocache dict=$dictionnary val=$k}
                </div>
              </div>

            </td>
          </tr>
        {/if}
      {/foreach}
    <tbody>
  </table>
  <h2>Valeurs Systèmes</h2>
  <table class="table table-striped table-sm">
    <thead>
      <tr>
        <th>Attribut</th>
        <th>Valeur</th>
        <th>Détails de l'attribut</th>
      </tr>
    </thead>
    <tbody>
      {foreach from=$allValues key=k item=vs}
        {if $k|in_array:$technical_infos}
          <tr>
            <td>{$k}</td>
            <td>
              {foreach from=$vs item=v}
                <span class="badge">{$v}</span>
              {/foreach}
            </td>
            <td>
              <div class="container">
                <a href="#{$k}" data-toggle="collapse"class="btn btn-success btn-{$dictionnary.$k.type}" ><span class="glyphicon glyphicon-{$dictionnary.$k.icon}"></span>  Description de {$k}</a>
                <div id="{$k}" class="collapse">
			{include file='template.tpl' nocache dict=$dictionnary val=$k}
                </div>
              </div>

            <td>
          </tr>
        {/if}
      {/foreach}
    <tbody>
  </table>
</div>
</div>
</body>
</html>
