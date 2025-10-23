# Salva media de eps por minuto

Esse Script abaixo basicamente salva a media por minuto do QRadar e gera um arquivo pronto em Markdown.

```
#!/bin/bash

# Copyright 2023 @ Arthur Hardt - ahardt@.com.br | https://www.linkedin.com/in/arthurbernardoescorciohardt/
# Script installed on this device: <DATE>
# This script is useless to analyze keep avarage EPS from /var/log/qradar.log
# Crontab - 0 11 * * * /root/dirqualquer/media-eps/coleta-eps.sh > /dev/null 2>>/root/dirqualquer/media-eps/log.txt

# Sai imediatamente se algum comando falhar

set -e

entrada="/var/log/qradar.log"
saida="/root/dirqualquer/media-eps/eps.txt"
log="/root/dirqualquer/media-eps/log.txt"
lock_file='/root/dirqualquer/media-eps/arquivo.lock'
dir="/root/dirqualquer/media-eps"

log() {
echo `date +%d/%m/%Y\ %H:%M:%S` " -> " $@ | tee -a $log
}

log "[1LOCK] Verificacao de execucao: arquivo de lock"

if [ -f "$lock_file" ]; then
        log "[LOCK] Script ja está sendo executado!!!"
        exit 1
else
        log "[LOCK] Arquivo foi criado!!!"
        touch "$lock_file"
fi

log "[2DIR] Primeira verificação: diretorio"

if [ -d "$dir" ];
      then
        log "[DIR] Diretorio ja existe"
      else
        mkdir -p $dir
        echo "[DIR] Diretorio $dir criado com sucesso!!!"
fi

log "[3ARQUIVO] Verificando arquivo para armazenar as linhas"


if [ -f "$saida" ];
      then
        log "[ARQUIVO] Arquivo eps.txt já existe"
      else
        touch "$saida"
        log "[ARQUIVO] Arquivo eps.txt criado com sucesso"
fi

log "[4LOG] Verificando arquivo de LOGS"

if [ -f "$log" ];
      then
        log "[ARQUIVO] Arquivo log.txt já existe"
      else
        touch "$log"
        log "[ARQUIVO] Arquivo log.txt criado com sucesso"
fi

log "[COLETA] O script vai comecar a coletar as linhas para o calculo da media de EPS"

while true;
do
tail -n0 -F "$entrada" | while read line;
      do
        linha=$(echo "$line" | grep -i 'ecs-ec-ingress\].*SourceMonitor.*event' | sed -n 's/^\(.\{15\} \).*\((60s: [0-9\.]\{1,\} eps)\).*\(Peak.*60s: [0-9\.]\{1,\} eps\).*$/\1 \2 \3 /p')
        # se $linha nao for nulo
        if [ -n "$linha" ];
        then
                echo "$linha" >> $saida
        fi
      done
done
```

# Formata arquivo

Esse script formata o arquivo em um Markdown

```
#!/bin/bash

output="media-eps.md"

rm "$output"
rm *.tmp

function criaArquivo {
    touch "$output"
}

criaArquivo

function escrever {
    echo -e "\n# $1\n" >> "$output"
}

function escrever2 {
    if [[ -n "$1" ]]; then  # Verifica se a linha não está vazia
        echo -e "## $1\n" >> "$output"
    fi
}

function escrever3 {
    if [[ -n "$1" ]]; then  # Verifica se a linha não está vazia
        echo -e "* $1" >> "$output"
    fi
}

function escrever4 {
    echo -e "  * $1" >> "$output"
}

find . -type f -name "*.txt" | while read -r arquivo; do
    escrever "Appliance - $(basename "$arquivo" .txt)"
    awk -F ' ' '{ print $1 }' "$arquivo" | uniq | grep .  > mes.tmp
    while read -r mes; do
        escrever2 "Mes - $mes"
        grep -E "^$mes" "$arquivo" | awk -F ' ' '{ print $2 }' | uniq > dia.tmp
        while read -r dia; do
            escrever3 "Dia - $dia"
            media=$(grep -E "^$mes\s+$dia" "$arquivo" | awk '{ sum += $5 ; n++ } END { if (n>0) print sum / n }')
            maiorPico=$(grep -E "^$mes\s+$dia" "$arquivo" | awk ' { print $12 } ' | sort -n | uniq | tail -1)
            mediaPico=$(grep -E "^$mes\s+$dia" "$arquivo" | awk '{ sum += $12 ; n++ } END { if (n>0) print sum / n }')
            escrever4 "Media da media: $media"
            escrever4 "Media do pico: $mediaPico"
            escrever4 "Maior pico encontrado: $maiorPico"
        done < dia.tmp
    done < mes.tmp
done

cat "$output"

```