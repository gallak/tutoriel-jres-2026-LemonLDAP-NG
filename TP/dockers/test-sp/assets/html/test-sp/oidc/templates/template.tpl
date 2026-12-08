<ul>
<li><b>Description</b> : {$dict.$val.info}
<li><b>Valuation</b> : {$dict.$val.valuation}

{if isset($dict.$val.values)}
<li><b>Valeurs possibles</b> :
<ul>
 {foreach from=$dict.$val.values item=val}
 <li>{$val}</li>
 {/foreach}
</ul>
{/if}
{if isset($dict.$val.dispo)}
<li><b>Disponibilité</b> : {$dict.$val.dispo}
{/if}

{if isset($dict.$val.url)}
<li><b>En savoir plus</b> :
<ul>
 {foreach from=$dict.$val.url item=val}
 <li><a href={$val}>{$val}</a></li>
 {/foreach}
</ul>
{/if}




</ul>
