# Aferição do risco

Rascunho de 10 de dezembro de 2026 (passo 4 do QNRCS). Liga os três pontos cegos aos casos reais (Target 2013, WannaCry 2017, Colonial Pipeline 2021) e decide o que se trata primeiro.

## 1. Método

Método simplificado, nosso: para cada cenário damos uma probabilidade e um impacto de 1 (baixo) a 3 (alto), e o risco é o produto dos dois.

| Risco | Pontuação |
|---|---|
| Alto | 6 a 9 |
| Médio | 4 |
| Baixo | 1 a 3 |

As pontuações são estimativas nossas, feitas para uma pequena organização de serviços com dados de clientes e de contabilidade. Não usam a Matriz de Risco do CNCS (Anexo II do regulamento de 2026), que ainda não foi aplicada. Fica como limitação e como trabalho possível, se houver tempo.

## 2. Ativos que mais pesam

| Ativo | Porquê |
|---|---|
| `ficheiros` (VM 221) | Guarda os dados da organização. Um ransomware aqui para o negócio |
| OPNsense (VM 100) | Se cai ou é alterado, perde-se a segmentação toda |
| Hipervisor (`pve`) | Aloja tudo. Quem o controla controla a infraestrutura |
| `wazuh` (VM 223) | Sem ele, não há deteção nem resposta |
| Acesso remoto (VPN) | É a porta de entrada de quem trabalha fora |
| `portal` e `glpi` | O portal é o host mais exposto à Internet |

## 3. Cenários de risco

| Id | Cenário | Caso real | Prob. | Impacto | Risco | Ponto cego |
|---|---|---|---|---|---|---|
| R1 | Um posto infetado ataca o servidor de ficheiros por uma porta permitida (SMB 445) | WannaCry | 2 | 3 | 6 Alto | 1 |
| R2 | Credencial ou chave da VPN comprometida e usada fora do perfil, sem 2FA | Colonial Pipeline | 2 | 3 | 6 Alto | 2 |
| R3 | Acesso de um fornecedor ou terceiro usado para chegar a sistemas internos | Target | 2 | 2 | 4 Médio | 1 e 2 |
| R4 | Movimento entre duas máquinas da mesma VLAN, sem passar pelo OPNsense | WannaCry | 2 | 2 | 4 Médio | 3 |
| R5 | Registos incompletos, apagados ou alterados, e sem retenção definida | Todos | 2 | 2 | 4 Médio | n/a |
| R6 | Conta da resposta automática (`wazuh-ar`) usada para alterar regras do OPNsense | n/a | 1 | 3 | 3 Baixo | n/a |
| R7 | Aplicação exposta (GLPI atrás do portal) com vulnerabilidades conhecidas | n/a | 2 | 2 | 4 Médio | n/a |
| R8 | Entrada pelo caminho de gestão do hipervisor (rede de casa ou Tailscale), fora do Wazuh | n/a | 1 | 3 | 3 Baixo | n/a |

## 4. O que já mitiga e o que falta

| Id | Controlos atuais | Lacuna que deixa o risco aberto |
|---|---|---|
| R1 | Segmentação por zonas (Financeiro e Staff não se veem), integridade de ficheiros (regra 100110), bloqueio automático de varrimentos (100100) | Ninguém olha para o conteúdo do tráfego permitido nem para o seu volume |
| R2 | Um perfil por departamento com âmbito mínimo, bloqueio automático que inclui a VPN, offboarding testado (T15) | Sem segundo fator, sem eventos de sessão, uma chave copiada serve noutro sítio sem alerta |
| R3 | DMZ isolada, portal só com o fluxo Self-Service, acessos por perfil | O acesso de um terceiro não fica ligado a uma pessoa nos registos |
| R4 | Firewall do Proxmox por VM e contentor, com entrada e saída bloqueadas | O SMB descartava-se sem registar onde não havia regra explícita (resolvido em A6 com o grupo `log-smb`; os registos desta firewall chegam ao Wazuh desde A4) |
| R5 | Wazuh central, NTP no OPNsense, fuso horário uniforme | Integridade dos registos só na própria máquina (somas encadeadas do Wazuh); os eventos de passagem da firewall ficam guardados desde A5 e a retenção do Proxmox passou a ser por tempo (90 dias, A6) |
| R6 | Privilégios da conta documentados, Gestão e Monitorização excluídas do bloqueio | A conta pode editar qualquer alias |
| R7 | Lista de caminhos permitidos no portal, sem saída para a Internet na VM | Versão do GLPI com correções por aplicar |
| R8 | Firewall do Proxmox só deixa 22 e 8006 a partir da rede de casa e da Tailscale, SSH só por chave, 2FA no painel | Esse caminho não é monitorizado |

## 5. Prioridades

1. **R1 e R2** (risco alto) são o centro do projeto, e correspondem aos pontos cegos 1 e 2. Tratam-se com o Suricata (camada 3), a identidade da VPN (camada 4) e a correlação (camada 5).
2. **R4 e R5** tiveram tratamento barato e rápido, já feito na camada 1 (A4 a A6): eventos de passagem da firewall guardados no Wazuh, agente Wazuh no `pve`, registo do SMB em todas as máquinas, retenção de 90 dias e integridade pelas somas SHA-256 encadeadas do próprio Wazuh.
3. **R3 e R7** tratam-se em parte com o que existe e com a atualização do GLPI (alteração A3).
4. **R6 e R8** têm risco baixo e ficam com a redução de privilégios e a limitação declarada.

## 6. Risco residual

Depois das camadas, esperamos que R1 e R2 desçam para Médio (a deteção melhora mas não impede o ataque). Não esperamos que desçam para Baixo: o Suricata só conhece assinaturas, o tráfego cifrado esconde o conteúdo, e a VPN continua sem segundo fator até haver MFA. O risco residual fica declarado no relatório.
