# Manage de Apps via API

Criado por Arthur Hardt em 06/11/2023

Última atualização realizada por Arthur Hardt em 06/11/2023

### Consultar Status

```
ipconsole=$(/opt/qradar/bin/myver -i); ahardt=$(psql -U qradar -t -c "select sessiontoken from authorized_service where sp_id = 1 and role_id = 2 order by createdate desc LIMIT 1;" | grep -oE '[A-Za-z0-9+/]{4}*([A-Za-z0-9+/]{4}|[A-Za-z0-9+/]{3}=|[A-Za-z0-9+/]{2}==)' | xargs java -jar /opt/qradar/jars/ibm-si-mks.jar decrypt); for i in $(curl -Ssk -X GET -H "SEC: $ahardt" -H 'Version: 19.0' -H 'Accept: application/json' "https://$ipconsole/api/gui_app_framework/applications?fields=application_state%20(application_id)" | jq -r .[].application_state.application_id); do curl -Ssk -X GET -H "SEC: $ahardt" -H 'Version: 19.0' -H 'Accept: application/json' "https://$ipconsole/api/gui_app_framework/applications/$i" | jq '.application_state | { application_id, status }'; done
```

### Consultar status de 10 em 10 segundos

```
watch -n5 'ipconsole=$(/opt/qradar/bin/myver -i); ahardt=$(psql -U qradar -t -c "select sessiontoken from authorized_service where sp_id = 1 and role_id = 2 order by createdate desc LIMIT 1;" | grep -oE "[A-Za-z0-9+/]{4}*([A-Za-z0-9+/]{4}|[A-Za-z0-9+/]{3}=|[A-Za-z0-9+/]{2}==)" | xargs java -jar /opt/qradar/jars/ibm-si-mks.jar decrypt); for i in $(curl -Ssk -X GET -H "SEC: $ahardt" -H "Version: 19.0" -H "Accept: application/json" "https://$ipconsole/api/gui_app_framework/applications?fields=application_state%20(application_id)" | jq -r ".[].application_state.application_id"); do curl -Ssk -X GET -H "SEC: $ahardt" -H "Version: 19.0" -H "Accept: application/json" "https://$ipconsole/api/gui_app_framework/applications/$i" | jq ".application_state | { application_id, status }"; done'
```

### Stop Apps tudo de uma vez

```
ipconsole=$(/opt/qradar/bin/myver -i); ahardt=$(psql -U qradar -t -c "select sessiontoken from authorized_service where sp_id = 1 and role_id = 2 order by createdate desc LIMIT 1;" | grep -oE '[A-Za-z0-9+/]{4}*([A-Za-z0-9+/]{4}|[A-Za-z0-9+/]{3}=|[A-Za-z0-9+/]{2}==)' | xargs java -jar /opt/qradar/jars/ibm-si-mks.jar decrypt); for i in $(curl -Ssk -X GET -H "SEC: $ahardt" -H 'Version: 19.0' -H 'Accept: application/json' "https://$ipconsole/api/gui_app_framework/applications?fields=application_state%20(application_id)" | jq -r .[].application_state.application_id); do curl -Ssk -X POST -H "SEC: $ahardt" -H 'Version: 19.0' -H 'Accept: application/json' "https://$ipconsole/api/gui_app_framework/applications/$i?status=STOPPED" | jq '.application_state | { application_id, status }'; done
```

### Stop Apps de 30 em 30 segundos

```
ipconsole=$(/opt/qradar/bin/myver -i); ahardt=$(psql -U qradar -t -c "select sessiontoken from authorized_service where sp_id = 1 and role_id = 2 order by createdate desc LIMIT 1;" | grep -oE '[A-Za-z0-9+/]{4}*([A-Za-z0-9+/]{4}|[A-Za-z0-9+/]{3}=|[A-Za-z0-9+/]{2}==)' | xargs java -jar /opt/qradar/jars/ibm-si-mks.jar decrypt); for i in $(curl -Ssk -X GET -H "SEC: $ahardt" -H 'Version: 19.0' -H 'Accept: application/json' "https://$ipconsole/api/gui_app_framework/applications?fields=application_state%20(application_id)" | jq -r .[].application_state.application_id); do sleep 30; curl -Ssk -X POST -H "SEC: $ahardt" -H 'Version: 19.0' -H 'Accept: application/json' "https://$ipconsole/api/gui_app_framework/applications/$i?status=STOPPED" | jq '.application_state | { application_id, status }'; done
```

### Run Apps

```
ipconsole=$(/opt/qradar/bin/myver -i); ahardt=$(psql -U qradar -t -c "select sessiontoken from authorized_service where sp_id = 1 and role_id = 2 order by createdate desc LIMIT 1;" | grep -oE '[A-Za-z0-9+/]{4}*([A-Za-z0-9+/]{4}|[A-Za-z0-9+/]{3}=|[A-Za-z0-9+/]{2}==)' | xargs java -jar /opt/qradar/jars/ibm-si-mks.jar decrypt); for i in $(curl -Ssk -X GET -H "SEC: $ahardt" -H 'Version: 19.0' -H 'Accept: application/json' "https://$ipconsole/api/gui_app_framework/applications?fields=application_state%20(application_id)" | jq -r .[].application_state.application_id); do curl -Ssk -X POST -H "SEC: $ahardt" -H 'Version: 19.0' -H 'Accept: application/json' "https://$ipconsole/api/gui_app_framework/applications/$i?status=RUNNING" | jq '.application_state | { application_id, status }'; done
```

### Run Apps de 50 em 50 segundos

```
ipconsole=$(/opt/qradar/bin/myver -i); ahardt=$(psql -U qradar -t -c "select sessiontoken from authorized_service where sp_id = 1 and role_id = 2 order by createdate desc LIMIT 1;" | grep -oE '[A-Za-z0-9+/]{4}*([A-Za-z0-9+/]{4}|[A-Za-z0-9+/]{3}=|[A-Za-z0-9+/]{2}==)' | xargs java -jar /opt/qradar/jars/ibm-si-mks.jar decrypt); for i in $(curl -Ssk -X GET -H "SEC: $ahardt" -H 'Version: 19.0' -H 'Accept: application/json' "https://$ipconsole/api/gui_app_framework/applications?fields=application_state%20(application_id)" | jq -r .[].application_state.application_id); do sleep 50; curl -Ssk -X POST -H "SEC: $ahardt" -H 'Version: 19.0' -H 'Accept: application/json' "https://$ipconsole/api/gui_app_framework/applications/$i?status=RUNNING" | jq '.application_state | { application_id, status }'; done
```