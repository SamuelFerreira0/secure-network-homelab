# Evidências

Saídas de texto dos testes descritos em `docs/plano-de-testes.md` e das verificações feitas para o perfil QNRCS (`docs/qnrcs/perfil-atual.md`), guardadas no momento em que cada uma foi feita. Não foram editadas, a não ser para retirar segredos (o repositório é público).

## Testes e verificações já no repositório

| Ficheiros | Teste | Subcategorias QNRCS que sustenta |
|---|---|---|
| `T01-convidados.txt` | T01 | PR.TP-4, PR.GA-5 |
| `T02-controlo.txt`, `T02-financeiro.txt`, `T02-staff.txt` | T02 | PR.TP-4, PR.GA-5 |
| `T03-financeiro.txt`, `T03-staff.txt` | T03 | PR.TP-4, PR.GA-5 |
| `T04-211.txt` a `T04-214.txt`, `T04-nomes-servicos.txt` | T04 | PR.GA-5 |
| `T05-partilhas.txt` | T05 | PR.GA-5 |
| `T06-smb.txt` | T06 | PR.TP-4 |
| `semana4-t07-portal.txt` | T07 | PR.TP-4 |
| `semana4-t08-dmz.txt` | T08 | PR.TP-4 |
| `semana6-deteccao-varrimento.txt`, `semana6-resposta-automatica.txt` | T09 | DE.MC-1, DE.MC-7, DE.AE-1, DE.AE-3 |
| `semana6-ssh.txt` | T10 | DE.MC-3, DE.MC-7 |
| `semana6-integridade.txt` | T11 | DE.MC-1, DE.MC-7 |
| `semana5-t13-onboarding.txt` | T13 | PR.GA-3 |
| `semana5-vpn-perfis.txt` | T14 | PR.GA-3 |
| `semana5-t15-offboarding-samba.txt`, `semana5-t15-offboarding-vpn.txt` | T15 | PR.GA-3 |
| `semana6-auditoria-contas.txt` | T15 | DE.MC-3, DE.MC-7, PR.GA-3 |
| `semana4-ssh-mariadb.txt` | Verificação de portas por máquina (SSH e MariaDB dos servidores) | PR.TP-4 |

Os testes T01 a T04 são anteriores à mudança do Wazuh para a VLAN 70, por isso o `wazuh` aparece em `10.10.20.40`.

## Semana 8

Ficheiros `semana8-*` produzidos no hipervisor e verificados antes de entrarem aqui (sem segredos).

| Ficheiro | Para quê | Subcategorias QNRCS |
|---|---|---|
| `semana8-portal-fw-entrada.txt`, `semana8-portal-fw-saida.txt` | Firewall do Proxmox do portal (A1) | PR.TP-4, PR.GA-5 |
| `semana8-caso3-portal.txt` | Repetição do caso 3 com a firewall do portal | PR.GA-5 |
| `semana8-portal-nginx-caminhos.txt`, `semana8-portal-cliente-fluxo.txt` | Lista de caminhos permitidos do proxy (A2) e fluxo do cliente | PR.TP-4, PR.GA-5 |
| `semana8-pve-ssh.txt` | SSH do hipervisor só por chave | PR.GA-3 |
| `semana8-wazuh-ar-privilegios.txt`, `semana8-wazuh-ar-exclusoes.txt` | Privilégios da conta da resposta automática e exclusões da resposta | PR.GA-5, DE.MC-1 |
| `semana8-fim-ficheiros.txt` | Exclusões da integridade de ficheiros | DE.MC-7 |
| `semana8-limpeza-admin-gestao.txt` | Limpeza da VM de administração | PR.GA-5 |
| `semana8-opnsense-recursos.txt`, `semana8-volume-logs.txt` | CPU, RAM e volume de registos por dia | PR.TP-1 |
| `semana8-glpi-2fa.txt` | Estado do 2FA por conta do GLPI (transcrição, nomes trocados por papel) | PR.GA-3 |
| `semana8-pve-2fa.txt` | Fatores 2FA do Proxmox (dois autenticadores TOTP e códigos de recuperação, sem segredos nem identificadores) | PR.GA-3 |

## Linha de base da firewall do Proxmox

| Ficheiro | Para quê | Subcategorias QNRCS |
|---|---|---|
| `semana10-baseline-pve-firewall-resumo.txt` | Contagem de bloqueios por dia e por VM de 15 de novembro a 10 de dezembro, recolhida a 10 de dezembro (devia ter sido a 1 de dezembro, mas o registo só roda quando tem movimento e nada se perdeu) | PR.TP-1, PR.GA-5 |

Os ficheiros originais ficam fora do repositório (têm endereços internos), com soma SHA-256.

## Camada 1 do QNRCS (semana 10)

| Ficheiro | Para quê | Subcategorias QNRCS |
|---|---|---|
| `semana10-camada1-pve-wazuh.txt` | Caminho do `pve` para o Wazuh (rota, regra F27, regra em `223.fw`), agente no `pve` com deteção de alterações, decodificador, regras 100200 e 100201 e alertas reais gerados | DE.MC-1, PR.GA-5, PR.TP-1 |
| `semana10-inventario-regras-opnsense.txt` | Inventário de todas as regras do OPNsense (interface, ação, origem, destino, registo): todas as regras ativas registam | DE.MC-1, PR.TP-1 |
| `semana10-opnsense-wan-estatica.txt` | WAN do OPNsense com IP estático, gateway e DNS (o IP por DHCP tinha mudado) | PR.GA-5 |
| `semana10-t22-same-vlan.txt` | T22: tráfego do `glpi` na mesma VLAN. Primeiro teste (para `ficheiros`, já registado por regra explícita), teste isolado para o OPNsense antes e depois do grupo `log-smb` (o 445 só passa a aparecer no registo depois) e alertas no Wazuh (regras 100201 e 100202, agente `pve`) | DE.MC-1, DE.AE-1, PR.TP-1 |
| `semana10-volume-registos.txt` | Volume dos eventos guardados com `logall_json` (primeira estimativa e medição de cerca de 1 h): eventos por hora, MB por dia e extrapolação a 90 dias | DE.MC-1, PR.TP-1 |

## Execução de novembro dos T07 e T13 a T16 (semana 7)

Cópias com as linhas que podiam conter chaves ou palavras-passe removidas e substituídas por uma marca. Os originais ficam fora do repositório.

| Ficheiro | Para quê | Subcategorias QNRCS |
|---|---|---|
| `semana7-t07-portal-externo.txt` | T07: portas do portal vistas da rede de casa (80 e 443 abertas, 22, 445, 3306 e 8006 fechadas), página do GLPI e redirecionamento da porta 80 para HTTPS | A ligar na matriz do relatório (secção 5.2) |
| `semana7-t13-onboarding.txt` | T13: onboarding de um utilizador por departamento, nove verificações de acesso às partilhas, ficheiros gerados e grupos (linhas removidas) | A ligar na matriz do relatório (secção 5.2) |
| `semana7-t13-t14-vpn.txt` | T13 e T14: VPN com os três perfis (handshake, portas abertas e fechadas por perfil, DNS pela VPN) | A ligar na matriz do relatório (secção 5.2) |
| `semana7-t14-vpn-staff.txt` | T14: perfil Staff da VPN (portas abertas e fechadas, DNS pela VPN) | A ligar na matriz do relatório (secção 5.2) |
| `semana7-t15-offboarding.txt` | T15: offboarding de um utilizador (acesso às partilhas antes e depois, registo e auditoria, linhas removidas) | A ligar na matriz do relatório (secção 5.2) |
| `semana7-t15-vpn.txt` | T15: VPN depois do offboarding (sem handshake, porta 445 fechada) | A ligar na matriz do relatório (secção 5.2) |
| `semana7-t15-auditoria.txt` | T15: alteração ao script de auditoria e resultado (contas desativadas listadas, 0 alertas, 3 avisos) | A ligar na matriz do relatório (secção 5.2) |
| `semana7-t16-vzdump-ficheiros.txt` | T16: backup da VM `ficheiros` com vzdump | A ligar na matriz do relatório (secção 5.2) |
| `semana7-t16-checksums-antes.txt` | T16: somas SHA-256, donos e permissões antes do backup | A ligar na matriz do relatório (secção 5.2) |
| `semana7-t16-restauro.txt` | T16: restauro numa VM nova e somas depois | A ligar na matriz do relatório (secção 5.2) |
| `semana7-t16-unbound.txt` | T16: consultas DNS, uma por segundo, com o Unbound parado | A ligar na matriz do relatório (secção 5.2) |

## Bateria final (semana 12)

| Ficheiro | Para quê | Subcategorias QNRCS |
|---|---|---|
| `semana12-t08-t12.txt` | T08 a T12 repetidos 5 vezes cada, com controlo positivo: resumo com média e desvio padrão no topo e as 25 rondas em bruto. T08 (contenção da DMZ e varrimento a partir do portal), T09 (varrimento SMB da Staff), T10 (SSH falhado), T11 (integridade do `smb.conf`) e T12 (agente desligado e recuperação) | A ligar na matriz do relatório (secção 5.2) |

## A partir da semana 9

Os testes T17 a T23 e as medições das camadas entram aqui com o prefixo `semanaN-` e passam a constar desta tabela, ligados à subcategoria que sustentam.
