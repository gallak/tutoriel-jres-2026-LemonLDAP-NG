<html>




<head>
  <title>Attributs utilisateurs</title>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <link rel="stylesheet" href="https://maxcdn.bootstrapcdn.com/bootstrap/3.4.1/css/bootstrap.min.css">
  <script src="https://ajax.googleapis.com/ajax/libs/jquery/3.6.1/jquery.min.js"></script>
  <script src="https://maxcdn.bootstrapcdn.com/bootstrap/3.4.1/js/bootstrap.min.js"></script>

<script>
$(document).ready(function(){
  $('[data-toggle="popover"]').popover();
});
</script>

</head>

	
	
	
<body>
<div class="container">
  <div class="jumbotron">
    <h2>Interface d'affichage des attributs</h2>
    <p>Cette interface vous permet de consulter les attribut utilisateurs et techniques.</p>
  </div>
</div>

<div class="container">
  <h2>Valeurs Utilisateurs</h2>
  <table class="table table-striped">
    <thead>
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
				<span class="badge">{$v}</span>
				{/foreach}
				</td>
			<td>
				
				<a href="#" data-toggle="popover" data-placement="left" title="Détails de {$k}" data-content="{include file=$fields.$k.file}" class="btn btn-success btn-{$fields.type.$k}" ><span class="glyphicon glyphicon-{$fields.icon.$k}"></span> Détails de l'attribut {$k|lower}</a>
			
			</td>
		</tr>
		{/if}
		{/foreach}
		
		
	<tbody>
</table>
</div>


<div class="container">
  <h2>Valeurs Système</h2>
  <table class="table table-striped">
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
		</td>
		
		<td>
			
				<a href="#" data-toggle="popover" data-placement="left" title="Détails de {$k}" data-content="{include file=$fields.$k.file}" class="btn btn-success btn-{$fields.type.technical}" ><span class="glyphicon glyphicon-{$fields.icon.technical}"></span> Détails de l'attribut {$k|lower}</a>
			</td>
		</tr>
		{/if}
		{/foreach}
	<tbody>
</table>
</div>
	</body>


</html>

