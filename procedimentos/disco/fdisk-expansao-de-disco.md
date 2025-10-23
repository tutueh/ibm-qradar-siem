# FDisk - Expansao de Disco

Criado por Arthur Hardt em 05/12/2022

Última atualização realizada por Arthur Hardt em 05/12/2022

### TOME MUITO CUIADO COM ESTE PROCEDIMENTO

## Extensão do /store

- Esse procedimento não precisa de reboot

- Muito mais seguro adicionar um disco, do que estender o disco já presente (o disco que contem dados)

- Pelo QRadar se tratar de um volume LVM (Logical Volume Group) é possível adicionar mais espao

- Este procedimento é limitado a 2TB

- **Procedimento que deve ser executado com MUITO CUIDADO**

---

1. Pedir ao cliente alocar um novo disco de Xgb ao Appliance que vai ser feito a extensão

2. ```fdisk -l```

Identifica qual foi o disco que entrou, neste caso foi o /dev/sdb

3. ```lsblk```

Este comando vai mostrar todo o particionamento do disco feito

3.1 - ```vgdisplay```

Verifica os Volume Group criados, no entanto, é possivel erificar o VG storerhel possui apenas 5.40GB livres, é nesse VG que precisamos adicionar 1TB, já que é nele onde está o /store

4. ```fdisk -l /dev/sdb1```

Isso é pra formatar o disco e criar o volume fisico: `fdisk /dev/sdb1`

Depois:

n

p

1 ou só enter que é default

2048 ou enter para default

enter para default

t

8e (tipo de partição)

w (write - pra gravar)

4.1 - ```lsblk```

Como é possível observar na imagem abaixo, o volume fisico SDB1 agora está na arvore de particionamento

5. ```partprobe```

Este comando vai informar o sistema operacional sobre alterações na tabela de partições

6. ```pvcreate /dev/sdb1```

Cria o volume fisico

7. ```vgextend storerhel /dev/sdb1```

Se você der o `vgdisplay`, vai ver que vai ter o espaço livre no storerhel, pois você extendeu o VG do storerhel com a nova particao

8. ```lvresize -L <tamanho final>GB /dev/storerhel/store```

Se atenta que o tamanho que você vai inserir, é o tamanho **FINAL** do disco, ou seja, se o /store já possui 1TB e você quer colocar 1TB, o tamanho que você vai colocar nesse comando é 1TB + 1TB = 2000GB

9. ```xfs_growfs /dev/storerhel/store```

Informa o File Server o novo tamanho da partição