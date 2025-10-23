# Parted - Expansao de Disco

Criado por Arthur Hardt em 06/06/2022

Última atualização realizada por Arthur Hardt em 06/11/2022

## Parted

- Consegue criar partições até 9.4 ZB (zettabytes)

- Parted cria usando GPT

- FDISK mais antigo utiliza MBR

1. `parted <particao>`

`mklabel gpt`

`mkpart primary <começo> <fim>`

`set <numero da particao> lvm on`

2. `partprobe`

3. `pvcreate /dev/sdb1`

4. `vgextend storerhel /dev/sdb1`

5. `lvresize -L xGB -r /dev/storerhel/store`

6. `xfs_growfs /dev/storerhel/store`


