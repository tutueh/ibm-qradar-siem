#!/bin/bash
diretorio='/root/ahardt/coleta-infos'
saida='/root/ahardt/coleta-infos/coleta.md'

function pulaLinha { echo -ne "\n" >> $saida; }
function duasLinha { echo -ne "\n\n" >> $saida; }
function escrever { echo -ne "\n$1\n" >> $saida; }
function codigo { echo -ne "\n\`\`\`$1" >> $saida; }
function info { echo -ne "\nINFO: $1\n"; }
function comentario { echo -ne "\n**Comentário do analista:** <COMENTARIO>\n" >> $saida; }
function titleInicial { echo -ne "\n# $1\n" >> $saida; }
function section { echo -ne "\n## $1\n" >> $saida; }
function title { echo -ne "\n### $1\n" >> $saida; }

info "[1]: Verificando diretorio"
if [ -d $diretorio ];
then
    info "Diretorio ja existe"
else
    info "Diretorio criado"
    mkdir -p $diretorio
fi

info "[2] Criação do arquivo Markdown"
mv $saida coleta-antigo.md
touch $saida

info "[3] Iniciando documento..."
titleInicial "Coleta"

escrever "Data de coleta dos dados: $(date)"

##########################################################################

info "[4] Obtendo informações tecnicas"

section "(1) Relação de Appliances no Ambiente"

title "(1.1) Aquitetura do ambiente"
escrever "Nessa topico são apresentados informações gerais sobre os Appliances do ambiente"
codigo "\n"
psql -U qradar -c "\x ON" -c "SELECT ip as \"IP\", hostname as \"Hostname\", cpus as \"CPU\", total_memory/1000000 as \"Memória (GB)\" FROM serverhost WHERE ip NOT LIKE '''Deleted%''';" | sed '/^Expanded display is on\./d' | sed 's/RECORD/Máquina/g' >> $saida
codigo

##########################################################################

info "[5] Obtendo as Informações do Disco das Appliances"

section "(2) Utilização de Disco nas Appliances"

title "(2.1) - Verificação do uso de disco"
escrever "Nessa verificação, são avaliadas a utlização de disco nas principais particões do QRadar: /store, /transient, /var/log e /opt"
codigo "\n"
/opt/qradar/support/all_servers.sh -C "df -h | grep -E '% (/store|/transient|/opt|/var/log)$'" >> $saida
codigo

##########################################################################

info "[6] Pesquisando as Log Sources Ativas"

section "(3) Log Souces Ativas no Ambiente"

title "(3.1) - Lista de Log Sources Ativas e com Coalesce"
escrever "Abaixo apresentamos uma lista das log sources ativas e com o coalesce ativo"
codigo "\n"
psql -U qradar -c "\x ON" -c "select id, hostname, devicename, devicedescription from sensordevice where deviceenabled='t' and sensordevice.coalesce_events='t';" >> $saida
codigo

title "(3.2) - Lista de Log Sources Ativas e sem Coalesce"
escrever "Abaixo apresentamos uma lista das log sources ativas e com o coalesce inativo"
codigo "\n"
psql -U qradar -c "\x ON" -c "select id, hostname, devicename, devicedescription from sensordevice where deviceenabled='t' and sensordevice.coalesce_events='f';" >> $saida
codigo

##########################################################################

info "[7] Pesquisando as Log Sources Inativas"

section "(4) Log Souces Inativas no Ambiente"

title "(4.1) - Lista de Log Sources Inativas"
escrever "Abaixo apresentamos uma lista das log sources inativas"
codigo "\n"
psql -U qradar -c "\x ON" -c "select id, hostname, devicename, devicedescription from sensordevice where deviceenabled='f';" >> $saida
codigo

##########################################################################

info "[8] Coletando a Versão QRadar SIEM"

section "(5) Versão do QRadar"

title "(5.1) - Versão do Produto"
escrever "Abaixo apresentamos a versão do QRadar SIEM"
codigo "\n"
/opt/qradar/bin/myver -v >> $saida
codigo

##########################################################################

info "[9] Coletando as Informações dos Dispositivos do Bloco Conectados ao Sistema"

section "(6) Informações dos Dispositivos do Bloco Conectados ao Sistema"

title "(6.1) - Dispositivos do Bloco Conectados ao Sistema"
escrever "Abaixo apresentamos os dispositivos do bloco conectados ao sistema de todas as appliances"
#codigo "\n"
#lsblk >> $saida codigo
codigo "\n"
/opt/qradar/support/all_servers.sh -C "lsblk" >> $saida
codigo

##########################################################################

info "[10] Coletando as Informações das Configurações de Montagem dos Discos"

section "(7) Informações das Configurações de Montagem dos Discos"

title "(7.1) - Configurações de Montagem dos Discos"
escrever "Abaixo apresentamos as configurações dos dispositivos montados e o seu ponto de montagem de todas as appliances"
#codigo "\n"
#cat /etc/fstab >> $saida codigo >> $saida codigo
codigo "\n"
/opt/qradar/support/all_servers.sh -C "cat /etc/fstab" >> $saida
codigo

##########################################################################

info "[11] Coleta Grupos de Volume"

section "(8) Grupos de Volume"

title "(8.1) - Grupos de Volume por Appliance"
escrever "Abaixo apresentamos os Grupos de Volume"
#codigo "\n"
#vgdisplay >> $saida codigo >> $saida codigo
codigo "\n"
/opt/qradar/support/all_servers.sh -C "vgdisplay" >> $saida
codigo

##########################################################################

info "[12] Coleta de Tarefas Periódicas"

section "(9) Tarefas Periódicas"

title "(9.1) - Tarefas Periódicas por Appliance"
escrever "Abaixo apresentamos as Tarefas Periódicas"
#codigo "\n"
#crontab -l >> $saida codigo >> $saida codigo
codigo "\n"
/opt/qradar/support/all_servers.sh -C "crontab -l" >> $saida
codigo