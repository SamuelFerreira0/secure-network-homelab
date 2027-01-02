# Procedimento de gestão e correlação de eventos

Documento 6 de 6 (rascunho de novembro de 2026, atualizado em janeiro de 2027). Serve de evidência para DE.AE-3 e, com o guia da secção 5, para DE.AE-1 (alinhada com o QNRCS, Quadro de Avaliação de Capacidades do CNCS). Versão 2.

## 1. Objetivo e âmbito

Definir como se recolhem, correlacionam e tratam os eventos de segurança, que fontes alimentam o Wazuh e como se aprende com cada incidente.

## 2. Fontes de eventos

| Fonte | Evento | Mecanismo | Estado |
|---|---|---|---|
| OPNsense (syslog UDP 514) | Bloqueios da firewall | Decoder `pf` do Wazuh, regras 87701 e 100100 | Ativo |
| Agentes Wazuh (6: cinco VMs e o `pve`) | Autenticação SSH falhada | Regras 5710 e 5712 | Ativo |
| Agentes Wazuh | Integridade de ficheiros (sistema e partilhas) | Regras 550 e 100110 | Ativo |
| Servidor Wazuh | Agente parado ou desligado | Regras 506, 504 e 503 | Ativo |
| Firewall do Proxmox (agente no `pve`) | Aceitações e descartes registados | `/var/log/pve-firewall.log`, decodificadores `pve-firewall` e `pve-firewall-group`, regras 100200, 100201 e 100202 | Ativo (A4, A6) |
| Agente Wazuh no `pve` | Alterações às regras do Proxmox e ao `sshd_config` do hipervisor | Integridade em tempo real, regras 550, 553 e 554 | Ativo (A4) |
| Suricata (IDS) | Alertas de rede, `eve.json` | Regras ET Open no OPNsense, envio por syslog, regra 100300 no Wazuh | Ativo, só na VLAN 20, em modo IDS (A7 a A9) |
| NetFlow | Fluxos entre zonas | Coletor open source | Não executado (camada 2), lacuna declarada |
| Identidade VPN | Sessões WireGuard por utilizador | Script `wg-sessao.sh` no OPNsense (de minuto a minuto), syslog e regras próprias no Wazuh | Ativo (A8 a A14), sem perfis ativos no estado final |

`cliente-convidado` e `portal` não têm agente, de propósito: a atividade deles vê-se nos registos da firewall.

## 3. Correlação

| Regra | O que correlaciona | Resposta |
|---|---|---|
| 100100 (nível 10) | 15 bloqueios da firewall com a mesma origem em `10.10.0.0/16`, em 30 s | A origem entra em `H_BLOQUEADOS` durante 5 minutos, por API |
| 100110 (nível 12) | 20 eventos de integridade em `/srv/samba` em 30 s | Alerta |
| 5710 e 5712 | Tentativas repetidas de SSH falhadas | Alerta |
| 504, 506 e 503 | Agente desligado, parado e recuperado | Alerta |
| 100200, 100201 e 100202 (níveis 3 e 5) | Evento da firewall do Proxmox, descarte e descarte de SMB (100202) | Alerta, sem resposta automática |
| 100300 (nível 5) | Alerta do Suricata na interface monitorizada | Alerta, sem resposta automática |
| 100310 (nível 3) | Evento de sessão da VPN, regra base das seguintes | Regista o evento |
| 100311 (nível 8) | Sessão de um par sem utilizador atribuído | Alerta |
| 100312 (nível 5) | Sessão da VPN aberta, com o utilizador | Alerta |
| 100313 (nível 5) | Sessão da VPN terminada ou inativa | Alerta |
| 100314 (nível 10) | A mesma chave passa a ser usada a partir de outro endereço | Alerta |
| 100320 (nível 12) | Bloqueios da regra 100100 com a origem no IP do par de teste (`10.10.90.50`), o que põe o utilizador no alerta | Alerta e o mesmo bloqueio da 100100 (A12) |
| 100330 (nível 10) | Sessão aberta em dia útil entre as 20:00 e as 08:00 | Alerta |
| 100331 (nível 10) | Sessão aberta ao fim de semana | Alerta |

Limites da resposta automática: não bloqueia a Gestão (inclui a VPN de Gestão), a Monitorização, os gateways `.1` nem origens fora de `10.10.0.0/16`. O bloqueio dura 300 s a contar do último disparo.

A correlação entre fontes só foi feita em parte (T21): a regra 100320 junta os bloqueios da firewall à identidade da VPN, e foi testada com o par de teste. Não há regras que juntem fluxo, IDS e identidade, nem painel dedicado nem um playbook por caso de uso.

## 4. Procedimento de tratamento de um alerta

1. **Ver:** abrir o alerta no painel do Wazuh e identificar a regra, a origem, o destino e a hora.
2. **Confirmar:** verificar se a origem está no inventário (documento 5) e se o fluxo está no modelo de referência (documento 1).
3. **Classificar:** falso positivo, tentativa legítima mal configurada ou incidente.
4. **Responder:** se a resposta automática atuou, confirmar o bloqueio e a saída da lista em `/var/ossec/logs/active-responses.log` (aparece `delete` ao fim de 300 s). Se não atuou e é incidente, bloquear a origem em `H_BLOQUEADOS` e isolar o ativo.
5. **Registar:** uma linha no registo de incidentes (secção 6).
6. **Aprender:** se foi falso positivo ou o alerta chegou tarde, ajustar a regra ou a lista de exclusões e registar a alteração no documento 4.

Nos testes, uma ligação bloqueada faz-se com um só SYN por destino e não se repete antes de aparecer o `delete`, porque cada disparo reinicia o temporizador de 5 minutos.

## 5. Guia curto de tratamento de alertas

Para quem não conhece o sistema, a ordem é: ver a regra e a origem, perguntar "está no inventário?", perguntar "este fluxo é normal?", conferir se o bloqueio automático atuou e só então decidir. Quem não sabe decidir não desbloqueia nem altera regras: regista o alerta e chama a Gestão. Como a formação formal está fora de âmbito (PR.FC), este guia é a medida declarada em substituição de um registo de formação.

## 6. Registo de incidentes

| Id | Data | Regra | Origem e destino | Classificação | Resposta | Lição |
|---|---|---|---|---|---|---|
| (sem incidentes reais) | | | | | | |

Os eventos dos testes ficam nos ficheiros de evidência (`evidencias/`). Este registo é para incidentes reais, e a organização é simulada.

## 7. Lições já incorporadas (melhoria contínua)

- A regra nativa 87702 dispara com o ruído da WAN e fica quatro minutos calada, o que escondia varrimentos internos. Passou a usar-se a regra 100100 própria, só para origens internas.
- O alerta de agente desligado demorou cerca de 24 minutos com `agents_disconnection_time` a 15m. Com 5m desceu para cerca de 9 minutos (T12). Ficou a 5m.
- O bloqueio no agente seria feito na máquina do atacante. A resposta passou a ser na firewall central, pela API do OPNsense.
- A integridade de ficheiros gerava ruído em ficheiros `.log` e `.swp`. Passaram a ser excluídos, e a exclusão fica declarada como ponto cego (documentada na semana 8).
- O ficheiro isco do plano (opcional, nível 3 de DE.AE-3) fica por fazer, caso haja tempo.

## 8. Limitações

- A correlação entre fontes limita-se aos bloqueios da firewall com a identidade da VPN (100320). O IP do utilizador está escrito na regra e o par de teste foi removido (A15), por isso hoje a regra não corresponde a nenhum utilizador real.
- O NetFlow (camada 2) não foi executado e é uma lacuna declarada, por isso não se detetam desvios de volume ou de padrão em fluxos permitidos.
- O Suricata só vê a VLAN 20, não bloqueia e não atualiza as regras sozinho. A deteção por assinatura não foi demonstrada (T17).
- Um acesso isolado ou um varrimento lento, abaixo de 15 bloqueios em 30 s, fica registado no Wazuh (`archives.json`) e é reconhecido pela regra base da firewall (87701), que não escreve alerta. Não dispara o bloqueio automático nem o alerta de nível alto da regra 100100.
- Desde A5, o Wazuh guarda todos os eventos (`logall_json`) e não só os alertas.
- Os tempos medidos de deteção são de laboratório.
