#!/bin/bash

# Copyright 2023 @ Arthur Hardt - https://www.linkedin.com/in/arthurbernardoescorciohardt/
# Monitoring Script

# Directory
diretorio='/root/dirqualquer/monitoring'
# Markdown output file
saida='/root/dirqualquer/monitoring/hc.md'
# Collect Authorized Token
token=$(psql -U qradar -t -c "select sessiontoken from authorized_service where sp_id = 1 and role_id = 2 order by createdate desc LIMIT 1;" | grep -oE '[A-Za-z0-9+/]{4}*([A-Za-z0-9+/]{4}|[A-Za-z0-9+/]{3}=|[A-Za-z0-9+/]{2}==)' | java -jar /opt/qradar/jars/ibm-si-mks.jar decrypt_command_line)
# Collect Console IP
ipConsole=$(/opt/qradar/bin/myver -i)

function pulaLinha {
    echo -ne "\n" >> $saida
}

function duasLinha {
    echo -ne "\n\n" >> $saida
}

function escrever {
    echo -ne "\n$1\n" >> $saida
}

function codigo {
    echo -ne "\n\`\`\`$1" >> $saida
}

function info {
    echo -ne "\nINFO: $1\n"
}

function comentario {
    echo -ne "\n**Comentário do analista:** $1\n" >> $saida
}

function titleInicial {
    echo -ne "\n# $1\n" >> $saida
}

function section {
    echo -ne "\n## $1\n" >> $saida
}

function title {
    echo -ne "\n### $1\n" >> $saida
}



info "[1]: Verificando diretorio"
if [ -d $diretorio ];
    then
        info "Diretorio ja existe"
    else
        info "Diretorio criado"
        mkdir -p $diretorio
fi

info "[2] Criação do arquivo Markdown"
rm -rf $saida
touch $saida

info "[3] Iniciando documento..."

titleInicial "Monitoring"

escrever "Data de coleta dos dados: $(date)"
escrever "Analista responsavél pela analise dos dados: **Arthur Hardt**"

info "[4] Obtendo section 1 - Overview do ambiente"

section "(1) Overview do ambiente"

title "(1.1) - Aquitetura do ambiente"

escrever "Nesse tópico são apresentadas informações gerais sobre os Appliances do ambiente. Essas informações são interessantes para verificar as configurações de hardware dos Appliances, e outras informações."

codigo "\n"
response=$(curl -S --silent -X GET -H "SEC: $token" -H 'Accept: application/json' "https://$ipConsole/api/config/deployment/hosts") && if [ -n "$response" ] && [ "$response" != "null" ]; then echo "$response" | jq -r 'map(select(.status != "Deleted")) | .[] | "IP = \(.private_ip)\nHostname = \(.hostname)\nID = \(.appliance.id | ascii_upcase)\nType = \(.appliance.type | ascii_upcase)\nMemória = \(.total_memory / 1000000 | tostring) GB\nMemória para Apps = \(.app_memory / 1000000 | tostring) GB\nCPU = \(.cpus) cores\nFPM alocado = \(.fpm_allocation)\nEPS alocado = \(.eps_allocation)\nComponentes = \(.components | join(", "))\nStatus = \(.status)\nEncriptação = \(.encryption_enabled | if . then "Enabled" else "Disabled" end)\nCompression = \(.compression_enabled | if . then "Enabled" else "Disabled" end)\n"'; else echo "A resposta da solicitação é nula."; fi >> $saida
codigo

comentario

title "(1.2) - Utilização de disco por payloads"

escrever "Nesse tópico é apresentado a quantidade de disco utilizado pelos payloads (dados brutos) por mês. Meses onde o consumo de disco foram menores que 1GB, não são apresentados. Esses dados são interessantes para acompanhar o crescimento da utilização de disco, já que, o constante aumento da media utilizada por mês, significa que um número maior de eventos está sendo recebido."

codigo "\n"

mediaMes_payloads='if [ -d /store/ariel/events/payloads ]; then
    for i in $(eval echo {$(ls -d1 /store/ariel/events/payloads/$(date +%Y)/*/ | sed "s/\/store\/ariel\/events\/payloads\/$(date +%Y)\///g" | awk -F"/" '\''{print $1}'\'' | head -1)..$(date +%-m)}); do
        tamanho=$(du -sh /store/ariel/events/payloads/$(date +%Y)/$i 2>/dev/null | awk '\''{ print $1 }'\'')
        totalDias=$(ls -d1 /store/ariel/events/payloads/$(date +%Y)/$i/* | sed "s/\/store\/ariel\/events\/payloads\/$(date +%Y)\/$i\///g" | sort -n | tail -n 1)
        if [[ $(numfmt --from=auto $tamanho) -ge 1000000000 ]]; then
            echo -ne "\nUtilização de disco no mês $i/$(date +%Y)\n"
            echo -ne "Mês inteiro: $tamanho\n"
            valorX=$(echo "$tamanho" | sed "s/G//")
            mediaDias=$(echo "scale=2; $valorX / $totalDias" | bc)
            printf "Media de consumo por dia (%d dias) - %.2f GB\n" "$totalDias" "$mediaDias"
        fi
    done
else
    echo -ne "AppHost - Não são armazenados eventos nesse Appliance\n"
fi
'

echo "$mediaMes_payloads" > /tmp/mediaPayload.sh

/opt/qradar/support/all_servers.sh -p /tmp/mediaPayload.sh -r /tmp >/dev/null

/opt/qradar/support/all_servers.sh -C "bash /tmp/mediaPayload.sh" >> $saida

/opt/qradar/support/all_servers.sh -C "rm -rf /tmp/mediaPayload.sh" >/dev/null

codigo

comentario

title "(1.3) - Utilização de disco por records"

escrever "Nesse tópico é apresentado a quantidade de disco utilizado pelos records (dados parseados e normalizados) por mês. Meses onde o consumo de disco foram menores que 1GB, não são apresentados. Esses dados são interessantes para acompanhar o crescimento da utilização de disco, já que, o constante aumento da media utilizada por mês, significa que um número maior de eventos está sendo recebido."

codigo "\n"

mediaMes_records='if [ -d /store/ariel/events/records ]; then
    for i in $(eval echo {$(ls -d1 /store/ariel/events/records/$(date +%Y)/*/ | sed "s/\/store\/ariel\/events\/records\/$(date +%Y)\///g" | awk -F"/" '\''{print $1}'\'' | head -1)..$(date +%-m)}); do
        tamanho=$(du -sh /store/ariel/events/records/$(date +%Y)/$i 2>/dev/null | awk '\''{ print $1 }'\'')
        totalDias=$(ls -d1 /store/ariel/events/records/$(date +%Y)/$i/* | sed "s/\/store\/ariel\/events\/records\/$(date +%Y)\/$i\///g" | sort -n | tail -n 1)
        if [[ $(numfmt --from=auto $tamanho) -ge 1000000000 ]]; then
            echo -ne "\nUtilização de disco no mês $i/$(date +%Y)\n"
            echo -ne "Mês inteiro: $tamanho\n"
            valorX=$(echo "$tamanho" | sed "s/G//")
            mediaDias=$(echo "scale=2; $valorX / $totalDias" | bc)
            printf "Media de consumo por dia (%d dias) - %.2f GB\n" "$totalDias" "$mediaDias"
        fi
    done
else
    echo -ne "AppHost - Não são armazenados eventos nesse Appliance\n"
fi
'

echo "$mediaMes_records" > /tmp/mediaRecords.sh

/opt/qradar/support/all_servers.sh -p /tmp/mediaRecords.sh -r /tmp >/dev/null

/opt/qradar/support/all_servers.sh -C "bash /tmp/mediaRecords.sh" >> $saida

/opt/qradar/support/all_servers.sh -C "rm -rf /tmp/mediaRecords.sh" >/dev/null

codigo

comentario

title "(1.4) - Ofensas"

escrever "Nessa tópico são apresentadas informações sobre as ofensas."
escrever "Active (1) - Uma ofensa que está recebendo eventos"
escrever "Dormant (2) - Uma ofensa que não recebe eventos há mais de 30 minutos"
escrever "Inactive (3) - Uma ofensa que não recebe eventos há mais de 5 dias"

codigo "\n"
psql -U qradar -c 'select active_code as "Código",count(*) as "Contagem" from offense group by active_code;' >> $saida
codigo

section "(2) - Logs Sources"

title "(2.1) Log Source Status"

escrever "Nesse tópico é apresentada a relação de Logs Sources com status de OK, Warning, Error e Not Available."
escrever "* **OK**: Log Source recebendo eventos normalmente"
escrever "* **Error**: Logs Source sem receber eventos ou algum erro de configuração"
escrever "* **Warning**: Logs Source com erro de configuração"
escrever "* **Not Available**: Não foi realizado o Deploy, ou Log Source nunca recebeu eventos"

codigo "\n"
curl -S --silent -X POST -H "SEC: $token" -H 'Accept: application/json' "https://$ipConsole/api/config/event_sources/log_source_management/log_source_statistics" | jq -r '.status[] | "\(.value) \(.count)"' | sed "s/ERROR/Error -/g" | sed "/DISABLED/d" | sed "s/NA/Not Available -/g" | sed "s/SUCCESS/OK -/g" | sed "s/WARNING/Warning -/g" >> $saida
codigo

title "(2.2) Log Source Type"

escrever "Nesse tópico é apresentada a relação do número de Logs Sources ativos por Log Source Type."

codigo "\n"
psql -U qradar -c "select devicetypename,count(*) from sensordevice join sensordevicetype on sensordevice.devicetypeid=sensordevicetype.id where deviceenabled='t' group by devicetypename order by count desc;" | sed 's/devicetypename/Log Source Type/g' >> $saida
codigo

title "(2.3) Logs Sources Ativos"

escrever "Nesse tópico é apresentada a relação de Logs Sources Ativos e Desativados."

logSourceDesativos=$(curl -S --silent -X POST -H "SEC: $token" -H 'Accept: application/json' "https://$ipConsole/api/config/event_sources/log_source_management/log_source_statistics" | jq -r '.enabled[0].count')
logSourceAtivos=$(curl -S --silent -X POST -H "SEC: $token" -H 'Accept: application/json' "https://$ipConsole/api/config/event_sources/log_source_management/log_source_statistics" | jq -r '.enabled[1].count')

escrever "* Ativos: **$logSourceAtivos**"
escrever "* Desativados: **$logSourceDesativos**"

info "Obtendo section 3 - Verificações"

section "(3) Verificações"

title "(3.1) - Verificação de disco"

escrever "Nessa verificação, são avaliadas a utlização de disco nas principais particões do QRadar: /store, /transient, /var/log e /opt."

codigo
/opt/qradar/support/all_servers.sh -C "df -h | grep -E '% (/store|/transient|/opt|/var/log)$'" >> $saida
codigo

comentario

title "(3.2) - Aplicativos"

escrever "Nessa verificação são avaliados os status dos aplicativos instalados no QRadar."

codigo "\n"
psql -U qradar -c "SELECT REPLACE(name, 'pulse.full_name', 'Pulse') as \"Nome do App\", substring(image_repo from 'qapp/\d{4}:(.*)') as \"Versao do App\", status as \"Status\", COALESCE(errors, 'Não possui nenhum erro') as \"Error\" FROM installed_application;" | sed '/^Expanded display is on\./d' | sed 's/RECORD/Aplicativo/g' >> $saida
codigo
comentario

title "(3.3) - Reference Set"

escrever "A IBM sugere que o máximo de elementos em um Reference Set seja de 500.000 elementos, e que a tabela de Refence Set tenha um tamanho máximo de 1GB. Reference Sets com uma tabela maior de 1GB e com numero de elementos maiores que 500.000 podem acarretar em problemas de perfomance ao ambiente e ao Tomcat. Assim, caso exista, é sugerido limpar os Reference Sets que ultrapassam o limite, e criar políticas de Time To Live para realizar a limpeza deles, impedindo que ultrapassem o limite determinado pela IBM."

codigo "\n"
psql -U qradar -c "select name as \"Nome do Refrence Set\",current_count as \"Numero de elemento\", time_to_live as \"Time to live\" from reference_data order by current_count desc;" | head -10 >> $saida
codigo "\n"
codigo "\n"
psql -U qradar -c "select tablename as \"Tabela\",mb as \"Tamanho em MB\" from q_table_size where tablename='reference_data_element';" >> $saida
codigo

comentario

title "(3.4) Logs Sources que não recebem eventos há mais de 3 dias"

codigo "\n"
psql -U qradar -c "select devicename as \"Nome do Log Source\",to_char(to_timestamp(timestamp_last_seen/1000), 'DD-MM-YYYY HH24:MI:SS') as \"Último evento recebido\" from sensordevice join sensordevicetype on sensordevice.devicetypeid=sensordevicetype.id where deviceenabled='t' and to_timestamp(timestamp_last_seen/1000) < (NOW() - interval '3 Days') order by \"Último evento recebido\" desc;" | sed "s/31-12-1969 21:00:00/Nunca recebeu/g" >> $saida
codigo

comentario "Validar se os Data Sources estão ativos/funcionando, caso estejam, necessário analisar a razão do Log Source não estar recebendo eventos, e então, realizar o Troubleshoot."

title "(3.5) Logs Sources Types que possuem Coalescing habilitado"

escrever "A IBM sugere desabilitar coalescing para servidores DNS, Proxy, Anti-Virus, Windows Servers e Endpoints, pois comumemente esses Logs Sources possuem campos normalizados que são únicos para um determinado payload. Assim, caso uma regra esteja analisando um desses campos normalizados, ela não funcionará corretamente. Caso não exista nenhuma regra criada que analise os campos customizados para determinado Log Source Type, pode se manter o Coalescing habilitado."

codigo "\n"
psql -U qradar -c "select devicetypename,count(*) from sensordevice join sensordevicetype on sensordevice.devicetypeid=sensordevicetype.id where deviceenabled='t' and coalesce_events='t' group by devicetypename order by count desc;" | sed 's/devicetypename/Log Source Type/g' >> $saida
codigo

comentario