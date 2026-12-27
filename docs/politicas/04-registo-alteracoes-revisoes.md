# Registo de alterações e de revisões das regras

Documento 4 de 6 (rascunho de 24 de novembro de 2026). Serve de evidência para PR.GA-5, PR.TP-4 e DE.AE-1 (alinhada com o QNRCS, Quadro de Avaliação de Capacidades do CNCS).

## 1. Objetivo e âmbito

Garantir que qualquer alteração às regras que filtram ou vigiam o tráfego fica pedida, testada e registada, e que as regras são revistas de forma periódica. Cobre:

- firewall do OPNsense (regras por zona, aliases `H_*` e `P_*`, `H_BLOQUEADOS`);
- firewall do Proxmox (`cluster.fw` e um ficheiro `.fw` por VM ou contentor);
- lista de caminhos permitidos do proxy do portal (nginx);
- regras próprias do Wazuh (`local_rules.xml`) e respostas ativas.

As configurações estão no repositório (`configs/`), por isso o histórico do Git é a segunda fonte de verdade deste registo.

## 2. Procedimento de alteração

1. Pedido: descrever a alteração e o motivo (um teste novo, um risco detetado, uma correção).
2. Preparação: snapshot da VM ou do contentor afetado com o nome `pre-sN-<assunto>` e cópia do ficheiro de configuração antes de o tocar.
3. Alteração: uma de cada vez e só por quem está no registo de responsáveis.
4. Teste: confirmar o que deve passar e o que deve ser bloqueado, com controlo positivo (confirmar que o tráfego chega ao ponto de observação) e guardar o resultado num ficheiro de evidência.
5. Reversão: deixar escrito o comando de reversão antes de alterar. Se o teste falhar, reverter e registar o motivo.
6. Registo: acrescentar uma linha à tabela da secção 5 e exportar a configuração nova para o Git.

## 3. Procedimento de revisão

- Periodicidade proposta: uma revisão no fim de cada semana de projeto e após qualquer alteração que abra um fluxo. Depois do projeto, mensal. Esta periodicidade é uma proposta nossa, ajustável.
- O que se verifica: regras abertas que já não são necessárias, regras sem registo ativo onde deviam tê-lo, privilégios de contas de serviço, caminhos expostos no portal, e a coerência entre a matriz de fluxos e as regras reais.
- Saída: uma linha na tabela da secção 6, com as decisões e o prazo de cada uma.

## 4. Responsabilidades

- Quem altera: Samuel e Hugo, cada um nos componentes que mantém.
- Quem confirma: o outro elemento do grupo, antes de uma alteração passar a fazer parte da linha de base.

## 5. Registo de alterações

Este registo começa a 24 de novembro de 2026 (semana 8). As alterações anteriores constam dos registos semanais (semanas 4 a 7) e do histórico do Git. As horas são as dos snapshots indicados (fuso WET).

| Id | Data | Componente | Alteração | Motivo | Snapshot | Evidência | Reversão |
|---|---|---|---|---|---|---|---|
| A1 | 2026-11-24, 13:25 | LXC 230 (portal) | Firewall do Proxmox ativada (`230.fw`, `firewall=1` na `net0`), política de entrada e saída DROP. Entrada: 80 e 443. Saída: DNS para `10.10.60.1` e 443 para o GLPI (`10.10.20.30`) | O portal, o host mais exposto, só tinha a proteção do OPNsense | `pre-s8-fw` | `semana8-portal-fw-entrada.txt`, `semana8-portal-fw-saida.txt`, `semana8-caso3-portal.txt` | `pct set 230` com `firewall=0` na `net0` |
| A2 | 2026-11-24, 13:31 | LXC 230 (nginx do portal) | Proxy do portal limitado a uma lista de caminhos do Self-Service (resto responde 403). Depois do teste do fluxo do cliente foram acrescentados `ajax/timeline.php` e `front/itilfollowup.form.php` | O portal passava todo o GLPI à frente, incluindo a administração | `pre-s8-nginx` | `semana8-portal-nginx-caminhos.txt`, `semana8-portal-cliente-fluxo.txt` | Restaurar a cópia de segurança do ficheiro do site e `nginx -s reload` |
| A4 | 2026-12-10, 13:18 a 14:20 | `pve`, OPNsense (VM 100) e Wazuh (VM 223): caminho dos registos do hipervisor (camada 1) | (1) Rota `10.10.70.10/32` via a WAN do OPNsense no `pve` (`post-up` em `interfaces`); (2) regra F27 na WAN do OPNsense, de `192.168.1.10` para `H_WAZUH:P_WAZUH`, com registo e sem `reply-to`; (3) `IN ACCEPT` na 1514 a partir de `192.168.1.10`, com registo, em `223.fw`; (4) agente Wazuh 4.14.9 no `pve` (chave inserida à mão, 1515 fechada), a ler `pve-firewall.log` e a vigiar `/etc/pve/firewall` e o `sshd_config`; (5) decodificador `pve-firewall` e regras 100200 e 100201 no manager; (6) IP estático `192.168.1.199` na WAN do OPNsense | O `pve` não estava em nenhuma VLAN e os registos da sua firewall e as alterações às suas regras não chegavam ao Wazuh (DE.MC-1, PR.GA-5, PR.TP-1). A WAN passou a IP fixo porque o endereço por DHCP mudou para `.180` e a rota ficou apontada ao antigo | `pre-s10-camada1` (VM 100 e VM 223); cópias `223.fw.pre-s10`, `interfaces.pre-s10` e `ossec.conf.pre-s10` | `semana10-camada1-pve-wazuh.txt`, `semana10-opnsense-wan-estatica.txt` | Apagar a rota e as regras de (2) e (3); `apt remove wazuh-agent` no `pve`; apagar os dois ficheiros `pve-firewall_*.xml` do manager e reiniciar; repor a WAN em DHCP |
| A5 | 2026-12-10, 15:15 | Wazuh (VM 223) | `logall_json` passou de `no` a `yes` no `ossec.conf` do manager (todos os eventos ficam em `archives.json`); reinício do manager | Guardar também os eventos de passagem da firewall, que antes eram analisados e descartados | `pre-s10-camada1` (VM 223); cópia `/root/ossec.conf.pre-s10-logall` | `semana10-volume-registos.txt` | Repor `logall_json` a `no` a partir da cópia e reiniciar o manager |
| A6 | 2026-12-10, 15:42 a 16:03 | Firewall do Proxmox (`cluster.fw`, 211 a 214, 221 a 223 e 230), Wazuh (VM 223) e `pve` (`logrotate`) | (1) Grupo `log-smb` no `cluster.fw` (TCP 135, 139 e 445, entrada e saída, com registo), aplicado com a linha `GROUP log-smb` no fim de cada `.fw`; (2) decoder `pve-firewall-group` e regra 100202 no Wazuh; (3) `logrotate` do `pve-firewall.log` com `rotate 365` e `maxage 90`; (4) cron no manager que apaga os registos do Wazuh com mais de 90 dias | O SMB entre máquinas era descartado sem registo pela `PVEFW-Drop` quando nenhuma regra explícita o apanhava antes (ponto cego 3); retenção de 90 dias da política 2 | Sem snapshot: cópias dos ficheiros alterados (`*.pre-s10b`, `pre-s10b/`, `pve-firewall.logrotate.pre-s10`, `/root/pve-dec.bak` e `/root/pve-rul.bak` no manager) | `semana10-t22-same-vlan.txt` | Repor as cópias dos `.fw` e do `cluster.fw`, retirar o decoder e a regra, repor o `logrotate` e apagar o cron |
| A7 | 2026-12-27, 15:11 a 15:28 | OPNsense (VM 100): Suricata na VLAN 20 (camada 3) | Suricata ativado em modo IDS (captura PCAP em direto, IPS desligado, sem modo promíscuo) só na interface `vlan02` (VLAN 20). Conjuntos de regras ET Open: `emerging-exploit`, `emerging-exploit_kit`, `emerging-netbios` e `emerging-scan`. Alertas enviados ao syslog (texto e EVE). Regra de utilizador de teste criada para o destino `10.10.20.20` e depois desativada. A tarefa de atualização automática das regras está desativada, por isso as regras ET não se atualizam sozinhas | Ver o tráfego permitido para a VLAN 20, em particular o SMB entre VLAN, que a firewall deixa passar sem o inspecionar (ponto cego 1) | `pre-camadas` | `semana11-suricata-antes.txt`, `semana11-suricata-depois.txt` | Desativar o IDS em Services, Intrusion Detection, Administration |
| A8 | 2026-12-27, 15:31 e 16:21 | OPNsense (VM 100): registo remoto para o Wazuh | No destino remoto `wazuh` (UDP `10.10.70.10:514`) as aplicações passaram de `filterlog` a `filterlog`, `suricata` e `wireguard` (`suricata` às 15:31, `wireguard` às 16:21) | Os alertas do Suricata e os eventos de sessão da VPN chegarem ao Wazuh | `pre-camadas` | `semana11-suricata-depois.txt`, `semana11-camada4-sessao-vpn.txt` | Retirar `suricata` e `wireguard` das aplicações do destino |
| A9 | 2026-12-27, 15:33 e 17:09 | Wazuh (VM 223): regras locais | Ficheiros novos `suricata_rules.xml` (regra 100300) e `wireguard_rules.xml` (regras 100310 a 100313) em `/var/ossec/etc/rules/`; reinício do manager | O Wazuh não tinha decoder para o Suricata nem regras para os eventos de sessão da VPN, por isso os eventos chegavam e não geravam alerta | `pre-camadas` | `semana11-suricata-depois.txt`, `semana11-camada4-sessao-vpn.txt`; cópias em `configs/wazuh/` | Apagar os dois ficheiros e reiniciar o manager |
| A10 | 2026-12-27, 15:45 | OPNsense (VM 100): WireGuard, instância `wg-escritorio` | Peer de teste `teste-pve` acrescentado (`10.10.90.50/32`), com um cliente temporário `wgtest` no `pve`. Temporário: a remover no fim dos testes (remoção por registar) | A linha de base não tinha nenhum peer, por isso não havia sessões para testar o ponto cego 2 | `pre-camadas` | `semana11-wireguard-sessao.txt` | Apagar o peer no OPNsense e `ip link del wgtest` no `pve` |
| A11 | 2026-12-27, 15:47 a 18:59 | OPNsense (VM 100): eventos de sessão da VPN (camada 4) | Script `wg-sessao.sh` com ficheiro de mapa chave para utilizador, ação do `configd` (`wgsessao`) e tarefa no Cron de minuto a minuto (`wgsessao run`). Escreve no syslog uma linha `SESSAO utilizador=... estado=up ou down` quando o handshake de um peer passa o limiar de 180 s. Os ficheiros ficam fora do `config.xml` | O WireGuard não gera eventos de sessão nem identifica o utilizador (ponto cego 2) | `pre-camadas` | `semana11-camada4-sessao-vpn.txt`; cópias em `configs/opnsense-scripts/` | Apagar a tarefa do Cron, a ação e o script |
| A12 | 2026-12-27, 20:23 a 20:30 | Wazuh (VM 223): identidade no alerta da VPN e resposta automática; `pve` (cliente de teste) | (1) Ficheiro novo `vpn_identidade_rules.xml` com a regra 100320, filha da 100100, que identifica o utilizador pelo IP do peer de teste (`10.10.90.50`, `teste-pve`); (2) `<rules_id>` da resposta ativa `opn-block` no `ossec.conf` passou de `100100` a `100100,100320`; reinício do manager; (3) no cliente de teste `wgtest` do `pve`, destino `10.10.20.20/32` acrescentado aos `allowed-ips` e rota /32 (temporário) | T21: pôr o nome do utilizador no alerta sem perder o bloqueio automático. Uma regra filha só aciona a resposta se o seu ID estiver na lista | `pre-camada5` (VM 223, 20:23) e cópia `/root/ossec.conf.pre-camada5` | `semana11-t21-varrimento-vpn.txt`; cópia em `configs/wazuh/vpn_identidade_rules.xml` | Repor o `ossec.conf` a partir da cópia, apagar o ficheiro de regras e reiniciar o manager |
| A13 | 2026-12-27, 21:16 a 21:33 | OPNsense (VM 100): script de sessões da VPN; Wazuh (VM 223): regra 100314; clientes de teste (`pve` e portátil) | (1) `wg-sessao.sh` passa a guardar o IP do endpoint de cada chave e a registar `estado=endpoint_alterado` (com `endpoint_anterior`) quando o IP muda com a sessão ativa; (2) ficheiro novo `z_wireguard_endpoint.xml` com a regra 100314 (nível 10), com nome começado por `z` porque o Wazuh carrega os ficheiros por ordem alfabética e a regra filha tem de vir depois da 100310; reinício do manager; (3) segunda interface de teste `wgtest2` no portátil com a mesma chave do peer `teste-pve`, temporária | T19: detetar a mesma chave a ser usada a partir de outro endereço | `pre-t19` (VMs 100 e 223, 21:16; a da VM 100 é crash-consistent porque o congelar do sistema de ficheiros falhou) e cópia `/usr/local/bin/wg-sessao.sh.pre-t19` | `semana11-t19-chave-dois-locais.txt`; cópias em `configs/opnsense-scripts/wg-sessao.sh` e `configs/wazuh/z_wireguard_endpoint.xml` | Repor o script a partir da cópia, apagar o ficheiro de regras e reiniciar o manager |

Alterações previstas depois da congelação de 1 de dezembro (serão registadas aqui quando feitas): A3 atualização do GLPI; redução dos privilégios da conta `wazuh-ar`; as camadas 2 e 5 (a camada 1 ficou feita em A4, A5 e A6, e as camadas 3 e 4 em A7 a A11, e a ligação da resposta automática à identidade da VPN em A12, e a deteção de endpoint alterado em A13).

## 6. Registo de revisões

| Id | Data | Âmbito | Revisor | Resultado | Decisões e prazo |
|---|---|---|---|---|---|
| R1 | 2026-11-24 | Revisão inicial, antes da congelação da linha de base | Samuel (confirmação do Hugo pendente) | Quatro pontos abertos, nenhum bloqueante | 1) `cluster.fw` ainda permite 22 e 8006 a partir de `192.168.1.0/24` e `100.64.0.0/10`: mantém-se, declarado como limitação de PR.GA-3. 2) A conta `wazuh-ar` pode editar qualquer alias do OPNsense: reduzir privilégios até 8 de dezembro, depois da congelação. 3) A firewall do Proxmox descarta SMB (135, 139, 445) sem registar: acrescentar regra explícita com registo depois da congelação. 4) Regras novas do portal verificadas (A1 e A2). |
| R2 | 2026-12-10 | Inventário das regras do OPNsense (todas as interfaces, o grupo WireGuard e a WAN) | Samuel (confirmação do Hugo pendente) | Todas as regras ativas, de passagem e de bloqueio, têm registo. Duas regras de DNS (`Financeiro a DNS` e `Staff a DNS`) estão desativadas, o que é coerente com o DNS forçado pelo OPNsense | Confirmar com o Hugo que a desativação é intencional. Os pontos 2 e 3 de R1 continuam abertos. Evidência: `semana10-inventario-regras-opnsense.txt` |
| R3 | 2026-12-10 | Verificação do ponto 3 da R1 (SMB sem registo) no teste T22 | Samuel | Ponto 3 confirmado só em parte e resolvido em A6 | O SMB só ficava sem registo quando nenhuma regra explícita o apanhava antes da `PVEFW-Drop`: o teste mostrou registo onde já havia regra explícita (`glpi` para `ficheiros`) e silêncio onde não havia (`glpi` para o OPNsense, contador da `PVEFW-Drop` a subir 5). Resolvido com o grupo `log-smb` (A6). |
| R4 | 2026-12-10 | Confirmação da leitura do PR.TP-4 no Quadro de Avaliação (página 68) | Grupo | Leitura "ou" confirmada: o Quadro aceita IDS/IPS, firewalls, proxies, WAFs ou outras soluções técnicas no nível 2. Sem alteração de níveis | Sem decisões novas. Documentos tocados: `matriz-conformidade.md` e `perfil-atual.md` |

## 7. Limitações

- Não há aprovação formal por uma terceira pessoa: a confirmação é entre os dois elementos do grupo.
- O registo é manual. A comparação automática entre a configuração ativa e a do Git está prevista como melhoria, não existe ainda.
