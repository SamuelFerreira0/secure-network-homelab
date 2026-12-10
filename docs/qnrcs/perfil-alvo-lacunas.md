# Perfil alvo e lacunas

Rascunho de 10 de dezembro de 2026 (passos 5 e 6 do QNRCS). Os níveis alvo saem do [risco](risco.md): o alvo de cada subcategoria é o nível que fecha o cenário de risco que lhe corresponde. Níveis atuais em [perfil atual](perfil-atual.md), critérios em [matriz](matriz-conformidade.md).

## 1. Perfil alvo

| Código | Atual | Alvo | Risco que trata | Porque este alvo |
|---|---|---|---|---|
| DE.AE-1 | 1 | 2 | R1 | Detetar desvios nos fluxos permitidos é o que falta ao ponto cego 1 |
| DE.MC-1 | 1 a 2 | 2 a 3 | R1 | O IDS dá o nível 2, a correlação de fontes aproxima do 3 |
| PR.TP-4 | 2 | 2 (3 viável) | R1, R7 | O nível 2 já está em grande parte, o 3 só pede registos de revisão |
| DE.MC-3 | 1 | 2 | R2 | Atribuir a atividade a um utilizador exige a identidade da VPN |
| DE.MC-7 | 1 a 2 | 2 | R1, R2 | IDS e registos de acesso do lado do servidor |
| PR.GA-3 | 1 | 3 | R2, R8 | É o maior salto e o risco mais alto de acesso remoto |
| PR.GA-5 | 2 parcial | 3 | R4, R6 | Registo de alterações, revisões e registos do Proxmox no Wazuh |
| ID.GA-3 | 2 parcial | 3 | R1 | Inventário mantido com descoberta automática (fluxos) |
| DE.AE-3 | 1 | 3 | R1, R2 | Correlação de fluxo, IDS e identidade |
| PR.TP-1 | 1 | 3 | R5 | Política, integridade e retenção dos registos |

## 2. Lacunas e o que as fecha

Esforço: B baixo, M médio, A alto. Estimativa nossa, para uma dupla com poucas horas por semana.

| Lacuna | Subcategorias | O que a fecha | Camada ou teste | Esforço |
|---|---|---|---|---|
| Registos do Proxmox fora do Wazuh (resolvido em A4), SMB sem registo (resolvido em A6) | PR.GA-5, PR.TP-1 | Agente Wazuh no `pve` (feito), grupo `log-smb` para o SMB (feito em A6), retenção de 90 dias (feita em A6) | Camada 1, T22 (feito) | B |
| Sem integridade dos registos | PR.TP-1 | SHA-256 diário dos ficheiros de alertas e de filtro | Camada 1 | B |
| Os eventos de passagem da firewall não ficam guardados no Wazuh (só os que geram alerta; resolvido em A5) | DE.MC-1, PR.TP-1, DE.AE-1 | Guardar todos os eventos (`logall_json`, feito em A5), cerca de 86 MB por dia numa hora de medição e retenção de 90 dias (feita em A6); a medição de 24 h fica para o T23 | Camada 1, T23 | B |
| Sem IDS | DE.MC-1, DE.MC-7, PR.TP-4 | Suricata em modo IDS, `eve.json` para o Wazuh | Camada 3, T17 | M |
| Sem identidade na VPN | PR.GA-3, DE.MC-3, DE.MC-7 | Script que lê o estado do WireGuard, associa a chave ao utilizador e envia ao Wazuh | Camada 4, T19 a T21 | M |
| Sem deteção de desvio em fluxos permitidos | DE.AE-1, ID.GA-3 | NetFlow do OPNsense e coletor | Camada 2, T18, T23 | A |
| Sem correlação entre fontes | DE.AE-3, DE.MC-1 | Regras Wazuh que juntam fluxo, IDS e identidade, painel, playbooks | Camada 5 | A |
| Sem segundo fator na VPN | PR.GA-3 | MFA no jump host, ou lacuna declarada | Decisão por tomar | M |
| Privilégios da `wazuh-ar` | PR.GA-5 | Reduzir ao mínimo necessário e testar | Alteração registada | B |
| GLPI com correções por aplicar | PR.TP-4, PR.GA-5 | Atualização (alteração A3) | Alteração registada | B |
| Registos de revisão periódica | PR.GA-5, PR.TP-4, PR.GA-3 | Preencher o registo de revisões a cada semana | Documento 4 | B |

## 3. Lacunas que ficam declaradas (não vale a pena tentar cumprir)

- Equipa dedicada de gestão de incidentes (DE.MC-1, nível 3): o grupo tem duas pessoas.
- Dispositivos cadastrados e registados (DE.MC-1, nível 3): exigiria NAC ou reservas por MAC, em espera.
- Formação dos colaboradores (DE.AE-1, nível 2): fora de âmbito. O guia do documento 6 é a medida declarada.
- Autenticação federada (PR.GA-3, nível 3): não há serviço de identidade central.
- Testes de intrusão feitos por terceiros (PR.GA-5, nível 3): só fazemos internos.

## 4. Ordem de trabalho proposta

1. Camada 1 e fecho dos itens de esforço baixo (a maior parte das lacunas fecha-se por aqui).
2. Camada 4, que é a que mais pesa em PR.GA-3 e fecha o ponto cego 2.
3. Camada 3, que fecha o ponto cego 1 e dá a evidência de IDS.
4. Camada 5 e testes T17 a T23.
5. Camada 2 em último lugar, e só se houver margem. É a de esforço mais alto e a que menos subcategorias fecha sozinha.
