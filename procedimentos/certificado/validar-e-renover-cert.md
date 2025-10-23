# Validar e renovar certificados

Criado por Arthur Hardt em 21/12/2023

Última atualização realizada por Arthur Hardt em 21/12/2023

### Validar certificados expirados no QRadar

Certificados expirados podem gerar problemas no QRadar, como por exemplo: Apps que pararam de funcionar.

### GUI

Você pode procurar por certificados expirados utilizando o Log Activity. Adicione um filtro buscando pelo QID **38750178** ou **38750179**, se houver algum certificado expirado, aparecerá eventos vindos do Log Source **System Notification**.

Já houveram casos que o certificado expirou e não foram encontrados eventos na GUI, por isso, utilize sempre a GUI e CLI para validar.

### CLI

```
for i in `/opt/qradar/ca/bin/si-qradarca list -print | awk -F ',' '{print $4}'`; do echo $i ; openssl verify -CAfile /etc/pki/tls/cert.pem $i; done
```

ou

```
/opt/qradar/support/validate_cert.sh
```

O **output** abaixo não possui nenhum certificado expirado.

```
/etc/pki/ca-trust/source/anchors/root-qradar-ca_ca.crt
/etc/pki/ca-trust/source/anchors/root-qradar-ca_ca.crt: OK
/etc/pki/ca-trust/source/anchors/intermediate-qradar-ca_ca.crt
/etc/pki/ca-trust/source/anchors/intermediate-qradar-ca_ca.crt: OK
/etc/httpd/conf/certs/cert.cert
/etc/httpd/conf/certs/cert.cert: OK
/etc/si-postfix/tls/si-postfix.cert
/etc/si-postfix/tls/si-postfix.cert: OK
/etc/ziptie-server/tls/certs/ziptie-server.cert
Error opening certificate file /etc/ziptie-server/tls/certs/ziptie-server.cert
139633567528848:error:02001002:system library:fopen:No such file or directory:bss_file.c:402:fopen('/etc/ziptie-server/tls/certs/ziptie-server.cert','r')
139633567528848:error:20074002:BIO routines:FILE_CTRL:system lib:bss_file.c:404:
unable to load certificate
/etc/conman/tls/conman_ca.crt
/etc/conman/tls/conman_ca.crt: OK
/etc/conman/tls/conman.cert
/etc/conman/tls/conman.cert: OK
/etc/tomcat/tls/conman/tomcat-client-conman.cert
/etc/tomcat/tls/conman/tomcat-client-conman.cert: OK
/etc/docker-distribution/tls/docker-distribution_ca.crt
/etc/docker-distribution/tls/docker-distribution_ca.crt: OK
/etc/docker-distribution/tls/docker-distribution.cert
/etc/docker-distribution/tls/docker-distribution.cert: OK
/etc/docker/tls/registry/docker-client-registry.cert
/etc/docker/tls/registry/docker-client-registry.cert: OK
/opt/qradar/conf/SAMLAuthentication/SP/QRadarSAML_ca.crt
/opt/qradar/conf/SAMLAuthentication/SP/QRadarSAML_ca.crt: OK
/opt/qradar/conf/SAMLAuthentication/SP/QRadarSAML.crt
/opt/qradar/conf/SAMLAuthentication/SP/QRadarSAML.crt: OK
/etc/docker/tls/si-docker_ca.crt
/etc/docker/tls/si-docker_ca.crt: OK
/etc/docker/tls/si-docker.cert
/etc/docker/tls/si-docker.cert: OK
/etc/traefik/tls/docker/traefik-client-docker.cert
/etc/traefik/tls/docker/traefik-client-docker.cert: OK
/etc/traefik/tls/traefik_ca.crt
/etc/traefik/tls/traefik_ca.crt: OK
/etc/traefik/tls/traefik.cert
/etc/traefik/tls/traefik.cert: OK
/etc/tomcat/tls/traefik/tomcat-client-traefik.cert
/etc/tomcat/tls/traefik/tomcat-client-traefik.cert: OK
```

O output abaixo **possui certificados expirados**:
```
for i in $(/opt/qradar/ca/bin/si-qradarca list -print | awk -F ',' '{print $4}'); do
    echo $i
    openssl verify -CAfile /etc/pki/tls/cert.pem $i
done
/etc/pki/ca-trust/source/anchors/root-qradar-ca_ca.crt
/etc/pki/ca-trust/source/anchors/root-qradar-ca_ca.crt: OK
/etc/pki/ca-trust/source/anchors/intermediate-qradar-ca_ca.crt
/etc/pki/ca-trust/source/anchors/intermediate-qradar-ca_ca.crt: OK
/etc/httpd/conf/certs/cert.cert
/etc/httpd/conf/certs/cert.cert: OK
/etc/si-postfix/tls/si-postfix.cert
/etc/si-postfix/tls/si-postfix.cert: OK
/etc/ziptie-server/tls/certs/ziptie-server.cert
Error opening certificate file /etc/ziptie-server/tls/certs/ziptie-server.cert
139705682614160:error:02001002:system library:fopen:No such file or directory:bss_file.c:402:fopen('/etc/ziptie-server/tls/certs/ziptie-server.cert','r')
139705682614160:error:20074002:BIO routines:FILE_CTRL:system lib:bss_file.c:404:
unable to load certificate
/etc/conman/tls/conman_ca.crt
/etc/conman/tls/conman_ca.crt: OK
/etc/conman/tls/conman.cert
/etc/conman/tls/conman.cert: OK
/etc/tomcat/tls/conman/tomcat-client-conman.cert
/etc/tomcat/tls/conman/tomcat-client-conman.cert: 
error 10 at 0 depth lookup:certificate has expired
OK
/etc/docker-distribution/tls/docker-distribution_ca.crt
/etc/docker-distribution/tls/docker-distribution_ca.crt: OK
/etc/docker-distribution/tls/docker-distribution.cert
/etc/docker-distribution/tls/docker-distribution.cert: OK
/etc/docker/tls/registry/docker-client-registry.cert
/etc/docker/tls/registry/docker-client-registry.cert: 
error 10 at 0 depth lookup:certificate has expired
OK
/opt/qradar/conf/SAMLAuthentication/SP/QRadarSAML_ca.crt
/opt/qradar/conf/SAMLAuthentication/SP/QRadarSAML_ca.crt: OK
/opt/qradar/conf/SAMLAuthentication/SP/QRadarSAML.crt
/opt/qradar/conf/SAMLAuthentication/SP/QRadarSAML.crt: OK
/etc/docker/tls/si-docker_ca.crt
/etc/docker/tls/si-docker_ca.crt: OK
/etc/docker/tls/si-docker.cert
/etc/docker/tls/si-docker.cert: OK
/etc/traefik/tls/docker/traefik-client-docker.cert
/etc/traefik/tls/docker/traefik-client-docker.cert: 
error 10 at 0 depth lookup:certificate has expired
OK
/etc/traefik/tls/traefik_ca.crt
/etc/traefik/tls/traefik_ca.crt: OK
/etc/traefik/tls/traefik.cert
/etc/traefik/tls/traefik.cert: OK
/etc/tomcat/tls/traefik/tomcat-client-traefik.cert
/etc/tomcat/tls/traefik/tomcat-client-traefik.cert: 
error 10 at 0 depth lookup:certificate has expired
OK
```

Você pode usar o comando abaixo pra CONFIRMAR se o certificado realmente esta expirado:

`openssl x509 -in /etc/traefik/tls/docker/traefik-client-docker.cert -text -noout | grep -A2 Validity`

**Exemplo output:**

```
openssl x509 -in /etc/traefik/tls/docker/traefik-client-docker.cert -text -noout | grep -A2 Validity
        Validity
            Not Before: Feb  7 14:41:12 2023 GMT
            Not After : May  8 14:41:12 2023 GMT
```

### Renovar certificados

1. Veja quais são os certificados expirados, no caso do output acima são:

traefik-client-docker, tomcat-client-traefik, docker-client-registry, tomcat-client-conman

2. Pega os IDs deles

```
CONSOLE [ root@qradar ~ ]# /opt/qradar/ca/bin/si-qradarca list -print | grep -E '(traefik-client-docker|tomcat-client-traefik|docker-client-registry|tomcat-client-conman)'
---- 17,mutual-client,/opt/qradar/ca/conf.d/tomcat-client-conman.json,/etc/tomcat/tls/conman/tomcat-client-conman.cert,3
---- 16,mutual-client,/opt/qradar/ca/conf.d/docker-engine-client-registry.json,/etc/docker/tls/registry/docker-client-registry.cert,5
---- 19,mutual-client,/opt/qradar/ca/conf.d/traefik-client-docker-engine.json,/etc/traefik/tls/docker/traefik-client-docker.cert,10
---- 18,mutual-client,/opt/qradar/ca/conf.d/tomcat-client-traefik.json,/etc/tomcat/tls/traefik/tomcat-client-traefik.cert,13
```

3. Renove os certificados

`/opt/qradar/ca/bin/reset-qradar-ca.sh <ID> --reset`

Segundo o -help, da pra você usar `:` como separador, mas ainda não testei

Output esperado:

```
/opt/qradar/ca/bin/reset-qradar-ca.sh 16 --reset
Start resetting the certificate from id 16
```

4. Verifique se deu tudo certo

Resultado esperado abaixo

```
for i in $(/opt/qradar/ca/bin/si-qradarca list -print | awk -F ',' '{print $4}'); do
    echo $i
    openssl verify -CAfile /etc/pki/tls/cert.pem $i
done

/etc/pki/ca-trust/source/anchors/root-qradar-ca_ca.crt
/etc/pki/ca-trust/source/anchors/root-qradar-ca_ca.crt: OK
/etc/pki/ca-trust/source/anchors/intermediate-qradar-ca_ca.crt
/etc/pki/ca-trust/source/anchors/intermediate-qradar-ca_ca.crt: OK
/etc/httpd/conf/certs/cert.cert
/etc/httpd/conf/certs/cert.cert: OK
/etc/si-postfix/tls/si-postfix.cert
/etc/si-postfix/tls/si-postfix.cert: OK
/etc/ziptie-server/tls/certs/ziptie-server.cert
Error opening certificate file /etc/ziptie-server/tls/certs/ziptie-server.cert
139757223933840:error:02001002:system library:fopen:No such file or directory:bss_file.c:402:fopen('/etc/ziptie-server/tls/certs/ziptie-server.cert','r')
139757223933840:error:20074002:BIO routines:FILE_CTRL:system lib:bss_file.c:404:
unable to load certificate
/etc/conman/tls/conman_ca.crt
/etc/conman/tls/conman_ca.crt: OK
/etc/conman/tls/conman.cert
/etc/conman/tls/conman.cert: OK
/etc/tomcat/tls/conman/tomcat-client-conman.cert
/etc/tomcat/tls/conman/tomcat-client-conman.cert: OK
/etc/docker-distribution/tls/docker-distribution_ca.crt
/etc/docker-distribution/tls/docker-distribution_ca.crt: OK
/etc/docker-distribution/tls/docker-distribution.cert
/etc/docker-distribution/tls/docker-distribution.cert: OK
/etc/docker/tls/registry/docker-client-registry.cert
/etc/docker/tls/registry/docker-client-registry.cert: OK
/opt/qradar/conf/SAMLAuthentication/SP/QRadarSAML_ca.crt
/opt/qradar/conf/SAMLAuthentication/SP/QRadarSAML_ca.crt: OK
/opt/qradar/conf/SAMLAuthentication/SP/QRadarSAML.crt
/opt/qradar/conf/SAMLAuthentication/SP/QRadarSAML.crt: OK
/etc/docker/tls/si-docker_ca.crt
/etc/docker/tls/si-docker_ca.crt: OK
/etc/docker/tls/si-docker.cert
/etc/docker/tls/si-docker.cert: OK
/etc/traefik/tls/docker/traefik-client-docker.cert
/etc/traefik/tls/docker/traefik-client-docker.cert: OK
/etc/traefik/tls/traefik_ca.crt
/etc/traefik/tls/traefik_ca.crt: OK
/etc/traefik/tls/traefik.cert
/etc/traefik/tls/traefik.cert: OK
/etc/tomcat/tls/traefik/tomcat-client-traefik.cert
/etc/tomcat/tls/traefik/tomcat-client-traefik.cert: OK
```

5. Depois faça restart da GUI

```
systemctl stop hostcontext
systemctl stop tomcat
systemctl stop hostservices
systemctl start hostservices
systemctl start hostcontext
systemctl start tomcat 
```

6. Faça restart do serviço que monitora os certificados

```
systemctl restart qradarca-monitor
```

7. Verifique se os Apps subiram corretamente utilizando o `/opt/qradar/support/qappmanager`