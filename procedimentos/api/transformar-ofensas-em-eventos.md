# Transformar ofenas em eventos

Criado por Arthur Hardt em 15/06/2023
Última atualização realizada por Arthur Hardt em 19/12/2023

### Chamada API e formatação

```
curl -X GET -H "SEC: <KEY>" -H "Range: items=0-1000" -H "Accept: application/json" "https://X.X.X.X/api/siem/offenses?fields=start_time%2C%20close_time%2C%20id%2C%20description%2C%20status%2C%20categories%2C%20category_count%2C%20assigned_to%2C%20closing_user%2C%20magnitude%2C%20event_count%2C%20domain_id%2C%20closing_reason_id" | jq -r --argjson dia "$(date -d "1 day ago" +%s | awk '{print $1 - 10800}')" '.[] | select((.start_time / 1000) > $dia) | "StartTime: \(((.start_time / 1000) - 10800 | strftime("%d-%m-%Y %H:%M:%S"))) | CloseTime: \(if .close_time != null then ((.close_time / 1000) - 10800 | strftime("%d-%m-%Y %H:%M:%S")) else "null" end) | OffenseID: \(.id) | OffenseName: \(.description | gsub("\n"; " ")) | OffenseStatus: \(.status) | OffenseCategories: \(.categories[0]) | OffenseCategoriesCount: \(.category_count) | UserAssigned: \(.assigned_to) | ClosingUser: \(.closing_user) | Magnitude: \(.magnitude) | EventCount: \(.event_count) | DomainID: \(.domain_id) | TimeDifference: \(if .close_time != null then (((.close_time - .start_time) / 1000) | floor) else "null" end) | ClosingReason: \(.closing_reason_id | if . == null then "null" else if . == 2 then "False-Positive, Tuned" elif . == 1 then "Non-Issue" elif . == 3 then "Policy Violation" elif . == 104 then "Falso-positivo" elif . == 304 then "Homologacao" elif . == 254 then "Quarantined / Dropped" elif . == 354 then "Recorrencia - Reportado" elif . == 255 then "Reported" elif . == 204 then "Resolvido" elif . == 154 then "Scan de rede" elif . == 305 then "Tenable.sc" elif . == 155 then "Tuning de Regras" else "null" end end)"'
```

### Script

```
# SEC Token
token=$(psql -U qradar -t -c "select sessiontoken from authorized_service where sp_id = 1 and role_id = 2 order by createdate desc LIMIT 1;" | grep -oE '[A-Za-z0-9+/]{4}*([A-Za-z0-9+/]{4}|[A-Za-z0-9+/]{3}=|[A-Za-z0-9+/]{2}==)' | java -jar /opt/qradar/jars/ibm-si-mks.jar decrypt_command_line)

# Arquivo temporário que armazena as ofensas-evento
arquivo_tmp="tmp.txt"

# Pega IP da Console
ipConsole=$(/opt/qradar/bin/myver -i)

# Chamada API e formata eventos
curl -s -X GET -H "SEC: $token" -H "Range: items=0-1000" -H "Accept: application/json" "https://$ipConsole/api/siem/offenses?fields=start_time%2C%20close_time%2C%20id%2C%20description%2C%20status%2C%20categories%2C%20category_count%2C%20assigned_to%2C%20closing_user%2C%20magnitude%2C%20event_count%2C%20domain_id%2C%20closing_reason_id" | jq -r --argjson dia "$(date -d '7 day ago' +%s | awk '{print $1 - 10800}')" '.[] | select((.start_time / 1000) > $dia) | "StartTime: \(((.start_time / 1000) - 10800 | strftime("%d-%m-%Y %H:%M:%S"))) | CloseTime: \(if .close_time != null then ((.close_time / 1000) - 10800 | strftime("%d-%m-%Y %H:%M:%S")) else "null" end) | OffenseID: \(.id) | OffenseName: \(.description | gsub("\n"; " ")) | OffenseStatus: \(.status) | OffenseCategories: \(.categories[0]) | OffenseCategoriesCount: \(.category_count) | UserAssigned: \(.assigned_to) | ClosingUser: \(.closing_user) | Magnitude: \(.magnitude) | EventCount: \(.event_count) | DomainID: \(.domain_id) | TimeDifference: \(if .close_time != null then (((.close_time - .start_time) / 1000) | floor) else "null" end) | ClosingReason: \(.closing_reason_id | if . == null then "null" else if . == 2 then "False-Positive, Tuned" elif . == 1 then "Non-Issue" elif . == 3 then "Policy Violation" elif . == 104 then "Falso-positivo" elif . == 304 then "Homologacao" elif . == 254 then "Quarantined / Dropped" elif . == 354 then "Recorrencia - Reportado" elif . == 255 then "Reported" elif . == 204 then "Resolvido" elif . == 154 then "Scan de rede" elif . == 305 then "Tenable.sc" elif . == 155 then "Tuning de Regras" else "null" end end)"' > "$arquivo_tmp"

# Envia eventos pro Log Source
/opt/qradar/bin/logrun.pl -f tmp.txt -u teste 10
```

### Outputs esperados

**Ofensa fechada**:

```
<182>Jun 06 10:15:41 teste StartTime: 30-05-2024 22:55:55 | CloseTime: 03-06-2024 14:08:18 | OffenseID: 77560 | OffenseName: Multiple Login Failures for Single Username  | OffenseStatus: CLOSED | OffenseCategories: User Login Failure | OffenseCategoriesCount: 1 | UserAssigned: asa.asas@test.com.br | ClosingUser: isdadasd@test.com.br | Magnitude: 1 | EventCount: 85 | DomainID: 3 | TimeDifference: 313942 | ClosingReason: Reported
```

**Ofensa aberta**:

```
<182>Jun 06 10:15:40 teste StartTime: 31-05-2024 14:20:29 | CloseTime: null | OffenseID: 77565 | OffenseName: Login failure to an expired account  | OffenseStatus: OPEN | OffenseCategories: Host Login Failed | OffenseCategoriesCount: 2 | UserAssigned: null | ClosingUser: null | Magnitude: 2 | EventCount: 2 | DomainID: 3 | TimeDifference: null | ClosingReason: null
```