# Abrir records em texto puro

Criado por AH em 09/02/2023

Última atualização realizada por AH em 09/02/2023

## Abrir records em texto

Como abrir um arquivo de records em texto. Assim, é possível vizualizar o que está sendo armazenado em determinado Appliance.

A leitura do link [https://www.ibm.com/support/pages/node/6379748](https://www.ibm.com/support/pages/node/6379748) pode auxiliar no melhor entendimento do funcionamento de retenção de eventos no QRadar.

### Nomenclatura dos arquivos

`/store/ariel/events/records/2023/11/8/0/events~8_0~233b6703c2143f2~ad4bb274e4736f2a~3`

Vamos utilizar o exemplo acima para entender do que se trata cada coisa:

`/store/ariel/events/records/2023/11/8/0/` - 08/11/2023 00:00, ou seja, esse diretorio contém apenas eventos entre 00:00 e 00:59
`events~8` - Minuto do evento, neste caso, minuto 08, ou seja, 00:08
`_0~233b6703c2143f2~ad4bb274e4736f2a` - hash
`~3` - Bucket ID, isso é usado para controlar a retenção do arquivo

Utilize o comando abaixo para entender qual Bucket ID o evento pertence:

`psql -U qradar -c "\x" -c "select * from retention order by bucket_id asc;"`

Utilize o comando abaixo para transformar o arquivo em texto:

```

/opt/qradar/bin/arielClient -d -db events --dump /store/ariel/events/records/2024/1/10/10/events\~27\_0\~43b9da1cfa114ef1\~86edfe9fe3dde57b\~0 \> bruto

```

Output do exemplo acima:

```

[root@qradar-console 0]\# cat /store/tmp/bruto.txt
com.q1labs.core.types.event.NormalizedEvent@71437f10[destinationPorts={},deviceEventId=0,deviceId=[ID],deviceTime=1699412878000,dstMACAddress=\<null\>,dstPostNATIPAddress=\<null\>,dstPostNATPort=0,dstPreNATIPAddress=\<null\>,dstPreNATPort=0,eventCollectorID=[ID],identityChangeEvent=\<null\>,logSourceIdentifier=10.0.0.1,obfuscationNormalizedEventProperties=\<null\>,obfuscationProperties=\<null\>,payload={...[CENSURADO]...},pcapID=0,protocolConfigId=0,qidDeviceTypeId=-1,qidEventCategory=FortiNet,qidEventId=deny,sourcePorts={},srcMACAddress=\<null\>,srcPostNATIPAddress=\<null\>,srcPostNATPort=0,srcPreNATIPAddress=\<null\>,srcPreNATPort=0,annotations=\<null\>,aqlCustomProperties=\<null\>,cachedResults=\<null\>,calculatedProperties=\<null\>,category=4003,credibility=5,customProperties=gnu.trove.TIntObjectHashMap@cffd7dbc,customPropertiesLock=java.util.concurrent.locks.ReentrantReadWriteLock@59d8889b[Write locks = 0, Read locks = 0],customRuleList=\<null\>,customRuleResultArray=com.q1labs.frameworks.util.Array=\> capacity: 1, size: 1, contents: [com.q1labs.core.types.networkevent.RuleResultRecord@24daa8e2],destination=5.6.7.8,destinationPort=3389,destinationV6=\<null\>,domainID=0,duration=1,epStorageTimeMap=\<null\>,eventAnnotations=\<null\>,eventCount=1,eventOffenseAnnotations=\<null\>,eventProcessorId=[ID],gccSet=\<null\>,historicalCorrelationId=0,intervalId=1699412880,offenseStartTime=0,persistentProperties=gnu.trove.TIntObjectHashMap@ce5c97,protocol=6,qid=20257872,relevance=5,severity=4,source=1.2.3.4,sourcePort=-23219,sourceV6=\<null\>,startTime=1699412878852,taggedFields=\<null\>,token=1,userName=\<null\>,bitmask={1,24,-74,-61,-72,0}]
com.q1labs.core.types.event.NormalizedEvent@9722eec3[destinationPorts={},deviceEventId=0,deviceId=[ID],deviceTime=1699412878000,dstMACAddress=\<null\>,dstPostNATIPAddress=\<null\>,dstPostNATPort=0,dstPreNATIPAddress=\<null\>,dstPreNATPort=0,eventCollectorID=[ID],identityChangeEvent=\<null\>,logSourceIdentifier=10.0.0.1,obfuscationNormalizedEventProperties=\<null\>,obfuscationProperties=\<null\>,payload={...[CENSURADO]...},pcapID=0,protocolConfigId=0,qidDeviceTypeId=-1,qidEventCategory=FortiNet,qidEventId=deny,sourcePorts={},srcMACAddress=\<null\>,srcPostNATIPAddress=\<null\>,srcPostNATPort=0,srcPreNATIPAddress=\<null\>,srcPreNATPort=0,annotations=\<null\>,aqlCustomProperties=\<null\>,cachedResults=\<null\>,calculatedProperties=\<null\>,category=4003,credibility=5,customProperties=gnu.trove.TIntObjectHashMap@917f0c42,customPropertiesLock=java.util.concurrent.locks.ReentrantReadWriteLock@5e174196[Write locks = 0, Read locks = 0],customRuleList=\<null\>,customRuleResultArray=com.q1labs.frameworks.util.Array=\> capacity: 1, size: 1, contents: [com.q1labs.core.types.networkevent.RuleResultRecord@96b5a628],destination=5.6.7.9,destinationPort=7777,destinationV6=\<null\>,domainID=0,duration=1,epStorageTimeMap=\<null\>,eventAnnotations=\<null\>,eventCount=1,eventOffenseAnnotations=\<null\>,eventProcessorId=[ID],gccSet=\<null\>,historicalCorrelationId=0,intervalId=1699412880,offenseStartTime=0,persistentProperties=gnu.trove.TIntObjectHashMap@ce5c97,protocol=6,qid=20257872,relevance=5,severity=4,source=1.2.3.5,sourcePort=-30504,sourceV6=\<null\>,startTime=1699412878852,taggedFields=\<null\>,token=1,userName=\<null\>,bitmask={1,24,-74,-61,-72,0}]
com.q1labs.core.types.event.NormalizedEvent@82f3c0d2[destinationPorts={},deviceEventId=0,deviceId=[ID],deviceTime=1699412878000,dstMACAddress=\<null\>,dstPostNATIPAddress=\<null\>,dstPostNATPort=0,dstPreNATIPAddress=\<null\>,dstPreNATPort=0,eventCollectorID=[ID],identityChangeEvent=\<null\>,logSourceIdentifier=10.0.0.1,obfuscationNormalizedEventProperties=\<null\>,obfuscationProperties=\<null\>,payload={...[CENSURADO]...},pcapID=0,protocolConfigId=0,qidDeviceTypeId=-1,qidEventCategory=FortiNet,qidEventId=deny,sourcePorts={},srcMACAddress=\<null\>,srcPostNATIPAddress=\<null\>,srcPostNATPort=0,srcPreNATIPAddress=\<null\>,srcPreNATPort=0,annotations=\<null\>,aqlCustomProperties=\<null\>,cachedResults=\<null\>,calculatedProperties=\<null\>,category=4003,credibility=5,customProperties=gnu.trove.TIntObjectHashMap@3b86938c,customPropertiesLock=java.util.concurrent.locks.ReentrantReadWriteLock@65bbf29e[Write locks = 0, Read locks = 0],customRuleList=\<null\>,customRuleResultArray=com.q1labs.frameworks.util.Array=\> capacity: 1, size: 1, contents: [com.q1labs.core.types.networkevent.RuleResultRecord@bc0cfec1],destination=5.6.7.10,destinationPort=5683,destinationV6=\<null\>,domainID=0,duration=3,epStorageTimeMap=\<null\>,eventAnnotations=\<null\>,eventCount=1,eventOffenseAnnotations=\<null\>,eventProcessorId=[ID],gccSet=\<null\>,historicalCorrelationId=0,intervalId=1699412880,offenseStartTime=0,persistentProperties=gnu.trove.TIntObjectHashMap@ce5c97,protocol=17,qid=20257872,relevance=5,severity=4,source=1.2.3.6,sourcePort=-16223,sourceV6=\<null\>,startTime=1699412878852,taggedFields=\<null\>,token=1,userName=\<null\>,bitmask={1,24,-74,-61,-72,0}]

```