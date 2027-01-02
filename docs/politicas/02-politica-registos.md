# Política de registos

Documento 2 de 6 (rascunho de 24 de novembro de 2026). Serve de evidência para PR.TP-1 e DE.MC-3 (alinhada com o QNRCS, Quadro de Avaliação de Capacidades do CNCS).

Versão 2 (janeiro de 2027): estado atual das fontes, da retenção e da integridade dos registos.

Cada ponto indica o estado atual. O que não foi executado fica marcado como lacuna declarada. As alterações feitas depois da congelação da linha de base de 1 de dezembro estão registadas no documento 4.

## 1. Objetivo e âmbito

Definir o que se regista, onde se guarda, durante quanto tempo, quem revê e como se protege a integridade dos registos. Aplica-se à infraestrutura do projeto: OPNsense, hipervisor Proxmox, servidores (GLPI, ficheiros, portal) e Wazuh.

## 2. O que se regista e onde

| Fonte | O que gera | Onde fica | Estado |
|---|---|---|---|
| OPNsense (firewall) | Tráfego bloqueado e regras com registo ativo | `/var/log/filter/filter_AAAAMMDD.log` no OPNsense e syslog para o Wazuh | Ativo |
| Firewall do Proxmox | Descartes de política por VM e contentor | `/var/log/pve-firewall.log` no hipervisor | Ativo, enviado ao Wazuh desde A4 (camada 1) |
| Agentes Wazuh (6: cinco VMs e o `pve`) | Autenticação SSH, integridade de ficheiros, auditoria de contas | Wazuh, `/var/ossec/logs/alerts/` | Ativo |
| Wazuh (manager) | Alertas e respostas ativas | `/var/ossec/logs/alerts/` e `active-responses.log` | Ativo |
| VPN (WireGuard) | Estado dos peers e identidade do utilizador | Wazuh, por script próprio | Ativo (camada 4), sem perfis ativos no estado final |
| IDS (Suricata) | Alertas de rede | Wazuh | Ativo, só na VLAN 20, em modo IDS |
| Fluxos (NetFlow) | Fluxos entre zonas | Coletor de fluxos | Não executado (camada 2), lacuna declarada |

Desde a alteração A5, o Wazuh guarda todos os eventos recebidos (`logall_json`, em `archives.json`) e não só os alertas.

## 3. Volumes medidos (semana 8)

| Fonte | Volume por dia |
|---|---|
| OPNsense, ficheiros de filtro | 0,3 a 11,3 MB (média de cerca de 4,3 MB, só nos dias em que o laboratório esteve ligado) |
| Firewall do Proxmox | 50 a 100 KB |
| Alertas do Wazuh | 0 a 517 KB (valores dos dias já comprimidos estão subestimados) |

O OPNsense tem 4 GB de RAM atribuídos, cerca de 0,6 GB em uso e 98,9% de CPU livre em repouso. Os valores servem de referência para medir o efeito das camadas novas.

## 4. Retenção

| Fonte | Hoje | Regra proposta |
|---|---|---|
| OPNsense, ficheiros de filtro | Mantidos desde 3 de outubro (28 ficheiros); a aplicação dos 90 dias não foi confirmada | 90 dias |
| Alertas do Wazuh | Mantidos desde novembro; limpeza aos 90 dias por uma tarefa diária (A6) | 90 dias |
| Todos os eventos do Wazuh (`archives.json`) | Guardados desde 10 de dezembro (A5); limpeza aos 90 dias pela mesma tarefa diária (A6) | 90 dias |
| Firewall do Proxmox | 90 dias por idade (`maxage 90`, A6); antes eram 7 rotações, que cobriam desde 19 de novembro | 90 dias (feito em A6) |

O prazo de 90 dias é uma proposta nossa: com os volumes medidos, o armazenamento necessário é de cerca de 86 MB por dia de eventos do Wazuh (7,7 GB em 90 dias sem compressão, medido durante uma hora de dia; o T23 contou eventos durante um dia, mas não mediu o espaço ocupado), mais os registos do Proxmox, que são de poucas dezenas de KB por dia. O Wazuh comprime os ficheiros ao rodá-los, por isso o espaço real deve ser bastante menor. Não vem de nenhuma exigência do Quadro nem de regulamento. O ficheiro `evidencias/semana10-baseline-pve-firewall-resumo.txt` é o resumo dos registos da firewall do Proxmox do período da linha de base (contagens de linhas por dia, VM ou contentor e veredicto), guardado nas evidências antes de a rotação os apagar.

## 5. Relógios e fuso horário

As VMs estão configuradas para sincronizar a hora por NTP com o OPNsense como origem, com a exceção do posto de convidados, que tenta usar servidores públicos e é bloqueado. Usam o mesmo fuso horário, para os registos de fontes diferentes se poderem correlacionar. A verificação do desvio de relógio entre fontes está prevista na revisão semanal. Verificámos a sincronização nas VMs da Gestão, do Financeiro, do Staff, dos ficheiros, do GLPI e do Wazuh, e no `pve`. Não a verificámos no posto de convidados, no `portal` nem no OPNsense.

## 6. Integridade dos registos

- O Wazuh gera um ficheiro `.sum` por cada ficheiro de alertas rodado, com o MD5, o SHA1 e o SHA256 do ficheiro e do encadeamento com o dia anterior. Conferimos o SHA256 num ficheiro de dezembro (`evidencias/semana12-integridade-registos.txt`).
- O Wazuh também verifica a integridade dos ficheiros das partilhas.
- Limite: os `.sum` ficam no mesmo servidor que os registos, sem cópia fora da máquina. Quem tenha acesso de administração ao manager pode refazê-los.
- A integridade dos ficheiros de filtro do OPNsense não foi verificada.

## 7. Acesso e revisão

- Acesso: só Samuel e Hugo, por conta nominal. Os registos incluem IP, utilizador e nomes de domínio, por isso não se copiam para fora do grupo.
- Revisão semanal dos alertas do Wazuh, prevista para o fim de cada semana de projeto, com o registo no documento 4.
- Métricas acompanhadas: alertas por dia, bloqueios automáticos por dia, volume de registos por fonte por dia, autenticações falhadas por origem e, com a identidade da VPN (camada 4), acessos por utilizador e fora do horário definido na política de acesso remoto.

## 8. Limitações

- A firewall do Proxmox limita o registo a 1 evento por segundo por regra: um varrimento intenso (por exemplo de SMB) fica registado a ritmo limitado, não pacote a pacote. O SMB passou a ser registado em todas as máquinas em A6.
- A firewall só vê o IP de origem, não o utilizador. A identidade vem dos eventos de sessão da VPN (camada 4). Nos alertas de bloqueio, a ligação ao utilizador só foi feita com o par de teste (regra 100320).
- O volume do OPNsense é de laboratório. Os testes de varrimento e bloqueio aumentam-no, por isso não representa uma organização real.
