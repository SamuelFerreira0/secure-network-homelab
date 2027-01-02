# Plano de testes

23 testes, com cenários baseados em incidentes reais (Target, WannaCry, Colonial Pipeline). Cada teste tem procedimento, resultado esperado, estado e evidência.

A evidência é a saída de texto guardada no momento do teste, em `evidencias/`. Não são capturas de ecrã. Os scripts usados estão em `scripts/testes/`.

## Estados

- **Passou:** executado com evidência e resultado igual ao esperado.
- **Parcial:** executado só em parte, falta o que está indicado.
- **Executado:** medição sem critério de passa ou falha, como a linha de base do T23.
- **Não executado:** fica como lacuna declarada.

## Resumo

| ID | Teste | Estado | Data | Evidência |
|---|---|---|---|---|
| T01 | Isolamento dos Convidados | Passou | 30 dez | `semana11-t01-isolamento-convidados.txt` |
| T02 | Proteção da Gestão | Passou | 30 dez | `semana11-t02-t03-isolamento-zonas.txt` |
| T03 | Separação Financeiro e Staff | Passou | 30 dez | `semana11-t02-t03-isolamento-zonas.txt` |
| T04 | DNS | Passou | 30 dez | `semana11-t04-dns.txt`, `semana12-r5-revisao.txt` |
| T05 | Permissões das partilhas | Passou | 30 dez | `semana11-t05-t06-partilhas-smb.txt` |
| T06 | SMB1 recusado | Passou | 30 dez | `semana11-t05-t06-partilhas-smb.txt` |
| T07 | Portal na DMZ | Passou | 20 nov | `semana7-t07-portal-externo.txt` |
| T08 | Contenção da DMZ | Passou | 31 dez | `semana12-t08-t12.txt` |
| T09 | Varrimento e bloqueio automático | Passou | 31 dez | `semana12-t08-t12.txt` |
| T10 | Autenticação SSH falhada | Passou | 31 dez | `semana12-t08-t12.txt` |
| T11 | Integridade de ficheiros | Passou | 31 dez | `semana12-t08-t12.txt` |
| T12 | Equipamento sem comunicação | Passou | 31 dez | `semana12-t08-t12.txt` |
| T13 | Onboarding | Passou | 21 nov | `semana7-t13-onboarding.txt`, `semana7-t13-t14-vpn.txt` |
| T14 | VPN com âmbito limitado | Passou | 10, 11 e 20 nov | `semana5-vpn-perfis.txt`, `semana7-t14-vpn-staff.txt` |
| T15 | Offboarding e revogação | Passou | 21 nov | `semana7-t15-*.txt` |
| T16 | Backup, restauro e falha | Passou | 21 nov | `semana7-t16-*.txt` |
| T17 | Movimento lateral por porta permitida | Parcial | 27 dez | `semana11-t17-assinaturas-smb.txt`, `semana11-suricata-depois.txt` |
| T18 | Exfiltração por volume | Não executado | | |
| T19 | Chave WireGuard em dois locais | Passou | 27 dez | `semana11-t19-chave-dois-locais.txt` |
| T20 | VPN fora de horas e fora do perfil | Parcial | 27 e 28 dez | `semana11-t20-*.txt` |
| T21 | Varrimento a partir da VPN | Passou | 27 dez | `semana11-t21-varrimento-vpn.txt` |
| T22 | Bloqueio dentro da mesma VLAN | Passou, com limites | 10, 27 e 28 dez | `semana10-t22-same-vlan.txt`, `semana11-t22-*.txt` |
| T23 | Linha de base de tráfego normal | Executado | 28 e 29 dez | `semana11-t23-linha-de-base.txt` |

Os testes T01 a T06 e T08 a T12 foram repetidos 5 vezes na bateria final. Os testes T07 e T13 a T16 não foram repetidos e ficam com os resultados de novembro.

Os testes T01 a T04 foram feitos pela primeira vez antes de o Wazuh passar para a VLAN 70 (semana 4). Nas evidências dessa primeira execução (`T01-*.txt` a `T04-*.txt`) o `wazuh` ainda aparece em `10.10.20.40`.

## Detalhe

### T01. Isolamento dos Convidados

- **Procedimento:** de `cliente-convidado`, ping, SSH (22) e SMB (445) para as VLANs 10, 20, 30 e 40, e acesso à Internet.
- **Esperado:** zonas internas bloqueadas e registadas, Internet a funcionar.
- **Observado:** portas 22 e 445 bloqueadas para as quatro zonas, 5 em 5, com a firewall da VM ligada (travam na firewall da VM) e desligada (travam no OPNsense). Os controlos de DNS e HTTPS passaram sempre. O ping não conta como prova, porque a firewall da VM descarta o ICMP.
- **Estado:** passou (30 dez).

### T02. Proteção da Gestão

- **Procedimento:** de `cliente-financeiro` e `cliente-staff`, SSH e HTTPS para `admin-gestao` e para a interface do OPNsense. De `admin-gestao`, SSH para os servidores.
- **Esperado:** bloqueado a partir do Financeiro e do Staff, a funcionar a partir da Gestão.
- **Observado:** portas 22 e 443 bloqueadas, 5 em 5. No 443 só o OPNsense trava, porque a firewall da VM deixa sair para qualquer destino. A Gestão abriu o SSH para o `ficheiros` (o `glpi` não foi testado). O OPNsense só foi testado no endereço da própria zona.
- **Estado:** passou (30 dez).

### T03. Separação Financeiro e Staff

- **Procedimento:** ping, SSH e SMB entre `cliente-financeiro` e `cliente-staff`, nos dois sentidos.
- **Esperado:** bloqueado nos dois sentidos.
- **Observado:** ping e porta 445 bloqueados nos dois sentidos, 5 em 5. O SSH não entrou na bateria final.
- **Estado:** passou (30 dez).

### T04. DNS

- **Procedimento:** resolver `ficheiros.escritorio.test` e um domínio externo em cada zona. Consulta direta dos Convidados ao Unbound e a um DNS público que a matriz de fluxos não permite.
- **Esperado:** as zonas internas resolvem os dois, os Convidados só o externo.
- **Observado:** como esperado, 5 em 5. A consulta dos Convidados ao Unbound foi bloqueada.
- **Achado:** com a firewall da VM desligada, uma consulta dos Convidados a `1.1.1.1` respondeu, porque a regra do OPNsense era mais larga do que a matriz de fluxos. Foi corrigida na alteração A17. Depois disso só o `9.9.9.9` respondeu.
- **Estado:** passou (30 dez).

### T05. Permissões das partilhas

- **Procedimento:** cada utilizador de teste tenta ler e escrever em todas as partilhas.
- **Esperado:** só acede às partilhas do seu grupo, com as permissões da tabela de acessos.
- **Observado:** os utilizadores do Financeiro e do Staff leem e escrevem só na partilha do seu departamento e leem `geral` sem poder escrever, 5 em 5. A Gestão não foi testada na bateria final, porque não há uma conta de teste ativa.
- **Estado:** passou (30 dez).

### T06. SMB1 recusado

- **Procedimento:** forçar o protocolo SMB1 com `smbclient` contra `ficheiros`.
- **Esperado:** ligação recusada.
- **Observado:** o SMB1 foi recusado, 5 em 5. O SMB2 também é recusado e o controlo com SMB3 funcionou.
- **Estado:** passou (30 dez).

### T07. Portal na DMZ

- **Procedimento:** a partir da rede do anfitrião, aceder ao portal e testar outras portas.
- **Esperado:** o portal funciona, as restantes portas ficam bloqueadas.
- **Observado:** portas 80 e 443 abertas e portas 22, 445, 3306 e 8006 fechadas. A página é a do GLPI e a porta 80 redireciona para HTTPS.
- **Nota:** o login do cliente externo foi verificado à mão no navegador, sem ficheiro de evidência.
- **Estado:** passou (20 nov).

### T08. Contenção da DMZ

- **Procedimento:** a partir de `portal` (assumido comprometido), tentar alcançar o `glpi` fora da 443 e as zonas Gestão, Financeiro, Staff, Servidores e Monitorização. Depois, um varrimento com a saída do `portal` aberta na firewall do Proxmox.
- **Esperado:** só o GLPI acessível e origem bloqueada no varrimento.
- **Observado:** nas 5 rondas só abriu a ligação ao GLPI na 443 (1 em 8). No varrimento, o `portal` foi bloqueado ao fim de 15 s.
- **Estado:** passou (31 dez).

### T09. Varrimento e bloqueio automático

- **Procedimento:** de `cliente-staff`, `nmap -p 445` sobre as VLANs 10 e 30, com a saída da VM aberta para `10.10.0.0/16` durante o teste (ver `docs/problemas.md`, problema 5).
- **Esperado:** nada aberto e origem bloqueada.
- **Observado:** nas 5 rondas os 512 endereços apareceram filtrados. O bloqueio chegou 1 a 2 s depois do início e o controlo positivo ficou bloqueado depois.
- **Estado:** passou (31 dez).

### T10. Autenticação SSH falhada

- **Procedimento:** 10 tentativas de SSH com utilizadores inexistentes, de `admin-gestao` para `ficheiros`.
- **Esperado:** alerta no Wazuh.
- **Observado:** em cada uma das 5 rondas, 9 alertas da regra 5710 e 1 da regra 5712, até 3 s.
- **Estado:** passou (31 dez).

### T11. Integridade de ficheiros

- **Procedimento:** alterar a configuração do Samba em `ficheiros` e repor o original.
- **Esperado:** alerta de integridade no Wazuh.
- **Observado:** em cada uma das 5 rondas, 2 alertas da regra 550 (nível 7).
- **Estado:** passou (31 dez).

### T12. Equipamento sem comunicação

- **Procedimento:** parar um cliente e depois repô-lo.
- **Esperado:** alerta de agente desligado e posterior recuperação.
- **Observado:** alerta 504 aos 496,6 s em média (5 rondas). Depois de ligar a VM, o alerta 503 chegou aos 34 a 35 s e o agente voltou a ativo aos 46 a 48 s.
- **Estado:** passou (31 dez).

### T13. Onboarding

- **Procedimento:** executar o procedimento para um utilizador novo em cada departamento.
- **Esperado:** lista de verificação cumprida nos três casos.
- **Observado:** as nove verificações de acesso às partilhas deram o esperado e a VPN dos três perfis fez handshake com o âmbito certo.
- **Falta:** registo da conta no GLPI.
- **Estado:** passou (21 nov).

### T14. VPN com âmbito limitado

- **Procedimento:** ligar com o perfil de cada departamento e tentar alcançar os recursos de cada zona.
- **Observado (10 e 11 nov):** o perfil da Gestão alcança o SSH dos servidores e da DMZ, o painel do Wazuh e o GLPI. O do Financeiro só alcança as partilhas e o GLPI. O DNS responde pela VPN.
- **Observado (20 nov):** com o perfil do Staff ficaram abertos o SMB do `ficheiros` e o HTTPS do `glpi`, e o DNS resolveu. Ficaram fechados o SSH do `ficheiros` e do `glpi`, o HTTPS do Wazuh, o SSH da Gestão, o SMB do Financeiro e o SSH do `portal`.
- **Estado:** passou.

### T15. Offboarding e revogação

- **Procedimento:** offboarding de um utilizador de teste, depois `audit-accounts.sh`.
- **Esperado:** login Samba falha, `wg show` sem handshake, a VPN não liga, conta inativa listada pela auditoria.
- **Observado:** acesso negado nas três partilhas, VPN sem handshake e porta 445 fechada. A auditoria lista as seis contas de teste desativadas, com 0 alertas e 3 avisos sobre contas antigas sem registo de onboarding.
- **Estado:** passou (21 nov).

### T16. Backup, restauro e falha

- **Procedimento:** backup de `ficheiros` e da configuração do OPNsense, parar o Unbound e medir o efeito, apagar `ficheiros` e restaurar.
- **Esperado:** sem DNS os clientes perdem a resolução de nomes. Depois do restauro os serviços voltam e os checksums dos dados coincidem.
- **Observado:** o backup de `ficheiros` demorou 17 s e o restauro numa VM nova 9 s. As 8 somas SHA-256, os donos, os grupos e as permissões ficaram iguais. Com o Unbound parado o DNS ficou indisponível, sem recuperação automática.
- **Limitação:** o backup está no mesmo SSD. Os tempos são uma única medição.
- **Estado:** passou (21 nov).


## Testes da reorientação QNRCS

Os T17 a T23 testam os três pontos cegos e dependem das camadas 1 a 5 (ver `docs/enquadramento.md`). Na bateria final repetimos os testes T01 a T06 e T08 a T12. Os testes T07 e T13 a T16 ficaram com os resultados de novembro.

Regras comuns previstas: controlo positivo antes de cada teste (confirmar que o tráfego chegou ao ponto de observação), pelo menos 5 repetições com média e dispersão. Métricas: deteção (sim ou não), tempo até ao alerta, atribuição correta ao utilizador, falsos positivos, carga de CPU e memória no OPNsense, volume de registos por dia.

| Teste | Cenário | Subcategorias QNRCS | Camadas | Resultado |
|---|---|---|---|---|
| T17 | Movimento lateral por porta permitida: assinaturas conhecidas de Staff para `ficheiros`:445, alerta do IDS com origem, destino e utilizador | DE.MC-1, DE.MC-3, DE.MC-7, PR.TP-4 | 3, 5 | Parcial. O IDS vê o SMB permitido e o alerta chega ao Wazuh (regra de teste, 5 em 5). A deteção por assinatura e a identificação do utilizador não foram demonstradas. Uma só execução com assinaturas reais |
| T18 | Exfiltração por volume: cópia massiva da partilha por um posto interno e por um utilizador VPN, alerta por desvio ao modelo de fluxos | DE.AE-1, DE.MC-7 | 2, 5 | Não executado. A camada 2 é uma lacuna declarada |
| T19 | Chave WireGuard copiada e usada em dois locais, alerta de endpoint alternado | PR.GA-3, DE.MC-7 | 4 | Passou. Mudança de endpoint alertada em 5 rondas. O uso em simultâneo nos dois locais pode não ser detetado |
| T20 | Utilizador VPN fora de horas e a tentar recursos fora do perfil, alerta com o nome e bloqueio registado | PR.GA-3, DE.MC-3 | 4, 5 | Parcial. Fora de horas gera alerta com o utilizador. Fora do perfil o evento é recebido, mas não gera alerta |
| T21 | Varrimento a partir da VPN, deteção e bloqueio automático com utilizador identificado | PR.GA-3, DE.AE-3 | 4, 5 | Passou. Deteção, identificação do par de teste e bloqueio nas 5 rondas. Não ficou demonstrado que o bloqueio corte tráfego permitido |
| T22 | Ligação entre duas VMs da mesma VLAN, bloqueio da firewall do Proxmox visível no Wazuh | PR.GA-5, PR.TP-1 | 1 | Passou, com limites. Bloqueios entre duas VMs visíveis no Wazuh em 5 rondas. Um só par e uma só VLAN. A regra 100202 não disparou nestas rondas |
| T23 | Linha de base de 24 h de tráfego normal simulado, contagem de falsos positivos | DE.AE-1, DE.AE-3 | 2, 5 | Executado. Uma corrida de cerca de 24 h, 283 rondas sem ciclos com falha, 1597 alertas, sem disparos das regras 100100 e 100300. A origem dos alertas de sessão e de autenticação no Proxmox e na VM de gestão não ficou confirmada |
