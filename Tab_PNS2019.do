/* Conforme conversamos na reunião do projeto nesta terça, pedimos a gentileza de analisares os dados de obesidade e algumas doenças da PNS. 
Nós precisamos das informações estratificadas por macrorregião, sexo, idade e raça/etnia. Dessa forma, envio um modelo de planilha pensando 
que nos envie uma para cada macrorregião do Brasil. Na planilha consta cada uma das doenças estudadas em uma aba e em cada uma das abas duas 
tabelas divididas por sexo para entrada das informações conforme a idade nas linhas e raça/etnia nas colunas.
O que precisamos é a prevalência de cada uma dessas 4 doenças conforme essas estratificações, considerando os devidos pesos amostrais do estudo.

No questionário da PNS as informações que precisamos são as seguintes:
obesidade: para chegar à prevalência de obesidade, é necessário calcular o IMC (peso/altura x altura) pelas variáveis P00103 (peso) e P00403 (altura). 
Após isso, chega-se à proporção de indivíduos obesos gerando uma nova variável em que terão obesidades aqueles indivíduos com IMC >= 30kg/m2
Doença coronariana: variável Q06306
Diabetes: variável Q03001
AVC: variável Q068 */

use "C:\PNS_2019\PNS_2019.dta" 	

svyset UPA_PNS [pweight=V00281], strata(V0024) vce(linearized) singleunit(certainty)

save "C:\PNS_2019\PNS_2019_tab.dta" 

clear all

use "C:\PNS_2019\PNS_2019_tab.dta" 		

/* Urbano ou rural */

gen urb=1 if V0026==1
replace urb=0 if V0026==2

/* Sexo */

gen sexo=0 if C006==1 /* Masculino */
replace sexo=1 if C006==2 /* Feminino */

label define sexo 0 "Homem" 1 "Mulher"
label values sexo sexo

/* Cor */

gen branco=1 if C009==1
replace branco=0 if C009==2 | C009==3 | C009==4 | C009==5

gen etnia=1 if C009==1 /*branca*/
replace etnia=2 if C009==2 /*preta*/
replace etnia=3 if C009==3 /*amarela*/
replace etnia=4 if C009==4 /*parda*/
replace etnia=5 if C009==5 /*indigena*/

/* UF e Regiao */

gen uf=V0001
gen regiao=1 if (30<=uf & uf<=39) /* SE */
replace regiao=2 if (40<=uf & uf<=49)  /* SU */
replace regiao=3 if (20<=uf & uf<=29)  /* NE */
replace regiao=4 if (10<=uf & uf<=19) /* NO */
replace regiao=5 if (50<=uf & uf<=59) /* CO */

label define regiao 1 "Sudeste" 2 "Sul" 3 "Nordeste" 4 "Norte" 5 "Centro-Oeste"
label values regiao regiao

gen SE=1 if regiao==1
replace SE=0 if regiao~=1

gen SU=1 if regiao==2
replace SU=0 if regiao~=2

gen NE=1 if regiao==3
replace NE=0 if regiao~=3

gen NO=1 if regiao==4
replace NO=0 if regiao~=4

gen CO=1 if regiao==5
replace CO=0 if regiao~=5

/* Idade */

gen idade=C008

drop if idade<20

drop if sexo==.

gen etaria=1 if (idade>=20 & idade<=29)
replace etaria=2 if (idade>=30 & idade<=39)
replace etaria=3 if (idade>=40 & idade<=49)
replace etaria=4 if (idade>=50 & idade<=59)
replace etaria=5 if (idade>=60 & idade<=69)
replace etaria=6 if (idade>=70 & idade<=79)
replace etaria=7 if idade>=80


/* doenças */

gen card=1 if Q06306==1
replace card=0 if Q06306==2

gen diab=1 if Q03001==1
replace diab=0 if Q03001==2

gen avc=1 if Q068==1
replace avc=0 if Q068==2

/* imc */

gen kg=P00103

gen alt=P00403

gen metros=alt/100

gen m2=metros^2

gen imc=kg/m2

gen obeso=1 if imc>=30
replace obeso=0 if imc<30

drop if imc==.
drop if card==.
drop if avc==.
drop if diab==.
drop if etnia==.
drop if etaria==.
drop if sexo==.

/* tabulações */

/* BR */
svy: tab diab
svy: tab obeso
svy: tab avc
svy: tab card 

/* SE */
svy: tab diab if regiao==1
svy: tab obeso if regiao==1
svy: tab avc if regiao==1
svy: tab card if regiao==1

/* SU */
svy: tab diab if regiao==2
svy: tab obeso if regiao==2
svy: tab avc if regiao==2
svy: tab card if regiao==2

/* NE */
svy: tab diab if regiao==3
svy: tab obeso if regiao==3
svy: tab avc if regiao==3
svy: tab card if regiao==3

/* NO */
svy: tab diab if regiao==4
svy: tab obeso if regiao==4
svy: tab avc if regiao==4
svy: tab card if regiao==4

/* C0 */ 
svy: tab diab if regiao==5
svy: tab obeso if regiao==5
svy: tab avc if regiao==5
svy: tab card if regiao==5   

/* Diabetes */ 

/* mulheres */
svy: tab diab if sexo==1 & etaria==1 & etnia==1 /*c11*/
svy: tab diab if sexo==1 & etaria==1 & etnia==2 /*c12*/
svy: tab diab if sexo==1 & etaria==1 & etnia==3 /*c13*/
svy: tab diab if sexo==1 & etaria==1 & etnia==4 /*c14*/
svy: tab diab if sexo==1 & etaria==1 & etnia==5 /*c15*/

svy: tab diab if sexo==1 & etaria==2 & etnia==1 /*c21*/
svy: tab diab if sexo==1 & etaria==2 & etnia==2 /*c22*/
svy: tab diab if sexo==1 & etaria==2 & etnia==3 /*c23*/
svy: tab diab if sexo==1 & etaria==2 & etnia==4 /*c24*/
svy: tab diab if sexo==1 & etaria==2 & etnia==5 /*c25*/

svy: tab diab if sexo==1 & etaria==3 & etnia==1 /*c31*/
svy: tab diab if sexo==1 & etaria==3 & etnia==2 /*c32*/
svy: tab diab if sexo==1 & etaria==3 & etnia==3 /*c33*/
svy: tab diab if sexo==1 & etaria==3 & etnia==4 /*c34*/
svy: tab diab if sexo==1 & etaria==3 & etnia==5 /*c35*/

svy: tab diab if sexo==1 & etaria==4 & etnia==1 /*c41*/
svy: tab diab if sexo==1 & etaria==4 & etnia==2 /*c42*/
svy: tab diab if sexo==1 & etaria==4 & etnia==3 /*c43*/
svy: tab diab if sexo==1 & etaria==4 & etnia==4 /*c44*/
svy: tab diab if sexo==1 & etaria==4 & etnia==5 /*c45*/

svy: tab diab if sexo==1 & etaria==5 & etnia==1 /*c51*/
svy: tab diab if sexo==1 & etaria==5 & etnia==2 /*c52*/
svy: tab diab if sexo==1 & etaria==5 & etnia==3 /*c53*/
svy: tab diab if sexo==1 & etaria==5 & etnia==4 /*c54*/
svy: tab diab if sexo==1 & etaria==5 & etnia==5 /*c55*/

svy: tab diab if sexo==1 & etaria==6 & etnia==1 /*c61*/
svy: tab diab if sexo==1 & etaria==6 & etnia==2 /*c62*/
svy: tab diab if sexo==1 & etaria==6 & etnia==3 /*c63*/
svy: tab diab if sexo==1 & etaria==6 & etnia==4 /*c64*/
svy: tab diab if sexo==1 & etaria==6 & etnia==5 /*c65*/

svy: tab diab if sexo==1 & etaria==7 & etnia==1 /*c71*/
svy: tab diab if sexo==1 & etaria==7 & etnia==2 /*c72*/
svy: tab diab if sexo==1 & etaria==7 & etnia==3 /*c73*/
svy: tab diab if sexo==1 & etaria==7 & etnia==4 /*c74*/
svy: tab diab if sexo==1 & etaria==7 & etnia==5 /*c75*/

/*homens*/
svy: tab diab if sexo==0 & etaria==1 & etnia==1 /*c11*/
svy: tab diab if sexo==0 & etaria==1 & etnia==2 /*c12*/
svy: tab diab if sexo==0 & etaria==1 & etnia==3 /*c13*/
svy: tab diab if sexo==0 & etaria==1 & etnia==4 /*c14*/
svy: tab diab if sexo==0 & etaria==1 & etnia==5 /*c15*/

svy: tab diab if sexo==0 & etaria==2 & etnia==1 /*c21*/
svy: tab diab if sexo==0 & etaria==2 & etnia==2 /*c22*/
svy: tab diab if sexo==0 & etaria==2 & etnia==3 /*c23*/
svy: tab diab if sexo==0 & etaria==2 & etnia==4 /*c24*/
svy: tab diab if sexo==0 & etaria==2 & etnia==5 /*c25*/

svy: tab diab if sexo==0 & etaria==3 & etnia==1 /*c31*/
svy: tab diab if sexo==0 & etaria==3 & etnia==2 /*c32*/
svy: tab diab if sexo==0 & etaria==3 & etnia==3 /*c33*/
svy: tab diab if sexo==0 & etaria==3 & etnia==4 /*c34*/
svy: tab diab if sexo==0 & etaria==3 & etnia==5 /*c35*/

svy: tab diab if sexo==0 & etaria==4 & etnia==1 /*c41*/
svy: tab diab if sexo==0 & etaria==4 & etnia==2 /*c42*/
svy: tab diab if sexo==0 & etaria==4 & etnia==3 /*c43*/
svy: tab diab if sexo==0 & etaria==4 & etnia==4 /*c44*/
svy: tab diab if sexo==0 & etaria==4 & etnia==5 /*c45*/

svy: tab diab if sexo==0 & etaria==5 & etnia==1 /*c51*/
svy: tab diab if sexo==0 & etaria==5 & etnia==2 /*c52*/
svy: tab diab if sexo==0 & etaria==5 & etnia==3 /*c53*/
svy: tab diab if sexo==0 & etaria==5 & etnia==4 /*c54*/
svy: tab diab if sexo==0 & etaria==5 & etnia==5 /*c55*/

svy: tab diab if sexo==0 & etaria==6 & etnia==1 /*c61*/
svy: tab diab if sexo==0 & etaria==6 & etnia==2 /*c62*/
svy: tab diab if sexo==0 & etaria==6 & etnia==3 /*c63*/
svy: tab diab if sexo==0 & etaria==6 & etnia==4 /*c64*/
svy: tab diab if sexo==0 & etaria==6 & etnia==5 /*c65*/

svy: tab diab if sexo==0 & etaria==7 & etnia==1 /*c71*/
svy: tab diab if sexo==0 & etaria==7 & etnia==2 /*c72*/
svy: tab diab if sexo==0 & etaria==7 & etnia==3 /*c73*/
svy: tab diab if sexo==0 & etaria==7 & etnia==4 /*c74*/
svy: tab diab if sexo==0 & etaria==7 & etnia==5 /*c75*/


/* Obesidade */

/* mulheres */
svy: tab obeso if sexo==1 & etaria==1 & etnia==1 /*c11*/
svy: tab obeso if sexo==1 & etaria==1 & etnia==2 /*c12*/
svy: tab obeso if sexo==1 & etaria==1 & etnia==3 /*c13*/
svy: tab obeso if sexo==1 & etaria==1 & etnia==4 /*c14*/
svy: tab obeso if sexo==1 & etaria==1 & etnia==5 /*c15*/

svy: tab obeso if sexo==1 & etaria==2 & etnia==1 /*c21*/
svy: tab obeso if sexo==1 & etaria==2 & etnia==2 /*c22*/
svy: tab obeso if sexo==1 & etaria==2 & etnia==3 /*c23*/
svy: tab obeso if sexo==1 & etaria==2 & etnia==4 /*c24*/
svy: tab obeso if sexo==1 & etaria==2 & etnia==5 /*c25*/

svy: tab obeso if sexo==1 & etaria==3 & etnia==1 /*c31*/
svy: tab obeso if sexo==1 & etaria==3 & etnia==2 /*c32*/
svy: tab obeso if sexo==1 & etaria==3 & etnia==3 /*c33*/
svy: tab obeso if sexo==1 & etaria==3 & etnia==4 /*c34*/
svy: tab obeso if sexo==1 & etaria==3 & etnia==5 /*c35*/

svy: tab obeso if sexo==1 & etaria==4 & etnia==1 /*c41*/
svy: tab obeso if sexo==1 & etaria==4 & etnia==2 /*c42*/
svy: tab obeso if sexo==1 & etaria==4 & etnia==3 /*c43*/
svy: tab obeso if sexo==1 & etaria==4 & etnia==4 /*c44*/
svy: tab obeso if sexo==1 & etaria==4 & etnia==5 /*c45*/

svy: tab obeso if sexo==1 & etaria==5 & etnia==1 /*c51*/
svy: tab obeso if sexo==1 & etaria==5 & etnia==2 /*c52*/
svy: tab obeso if sexo==1 & etaria==5 & etnia==3 /*c53*/
svy: tab obeso if sexo==1 & etaria==5 & etnia==4 /*c54*/
svy: tab obeso if sexo==1 & etaria==5 & etnia==5 /*c55*/

svy: tab obeso if sexo==1 & etaria==6 & etnia==1 /*c61*/
svy: tab obeso if sexo==1 & etaria==6 & etnia==2 /*c62*/
svy: tab obeso if sexo==1 & etaria==6 & etnia==3 /*c63*/
svy: tab obeso if sexo==1 & etaria==6 & etnia==4 /*c64*/
svy: tab obeso if sexo==1 & etaria==6 & etnia==5 /*c65*/

svy: tab obeso if sexo==1 & etaria==7 & etnia==1 /*c71*/
svy: tab obeso if sexo==1 & etaria==7 & etnia==2 /*c72*/
svy: tab obeso if sexo==1 & etaria==7 & etnia==3 /*c73*/
svy: tab obeso if sexo==1 & etaria==7 & etnia==4 /*c74*/
svy: tab obeso if sexo==1 & etaria==7 & etnia==5 /*c75*/

/*homens*/
svy: tab obeso if sexo==0 & etaria==1 & etnia==1 /*c11*/
svy: tab obeso if sexo==0 & etaria==1 & etnia==2 /*c12*/
svy: tab obeso if sexo==0 & etaria==1 & etnia==3 /*c13*/
svy: tab obeso if sexo==0 & etaria==1 & etnia==4 /*c14*/
svy: tab obeso if sexo==0 & etaria==1 & etnia==5 /*c15*/

svy: tab obeso if sexo==0 & etaria==2 & etnia==1 /*c21*/
svy: tab obeso if sexo==0 & etaria==2 & etnia==2 /*c22*/
svy: tab obeso if sexo==0 & etaria==2 & etnia==3 /*c23*/
svy: tab obeso if sexo==0 & etaria==2 & etnia==4 /*c24*/
svy: tab obeso if sexo==0 & etaria==2 & etnia==5 /*c25*/

svy: tab obeso if sexo==0 & etaria==3 & etnia==1 /*c31*/
svy: tab obeso if sexo==0 & etaria==3 & etnia==2 /*c32*/
svy: tab obeso if sexo==0 & etaria==3 & etnia==3 /*c33*/
svy: tab obeso if sexo==0 & etaria==3 & etnia==4 /*c34*/
svy: tab obeso if sexo==0 & etaria==3 & etnia==5 /*c35*/

svy: tab obeso if sexo==0 & etaria==4 & etnia==1 /*c41*/
svy: tab obeso if sexo==0 & etaria==4 & etnia==2 /*c42*/
svy: tab obeso if sexo==0 & etaria==4 & etnia==3 /*c43*/
svy: tab obeso if sexo==0 & etaria==4 & etnia==4 /*c44*/
svy: tab obeso if sexo==0 & etaria==4 & etnia==5 /*c45*/

svy: tab obeso if sexo==0 & etaria==5 & etnia==1 /*c51*/
svy: tab obeso if sexo==0 & etaria==5 & etnia==2 /*c52*/
svy: tab obeso if sexo==0 & etaria==5 & etnia==3 /*c53*/
svy: tab obeso if sexo==0 & etaria==5 & etnia==4 /*c54*/
svy: tab obeso if sexo==0 & etaria==5 & etnia==5 /*c55*/

svy: tab obeso if sexo==0 & etaria==6 & etnia==1 /*c61*/
svy: tab obeso if sexo==0 & etaria==6 & etnia==2 /*c62*/
svy: tab obeso if sexo==0 & etaria==6 & etnia==3 /*c63*/
svy: tab obeso if sexo==0 & etaria==6 & etnia==4 /*c64*/
svy: tab obeso if sexo==0 & etaria==6 & etnia==5 /*c65*/

svy: tab obeso if sexo==0 & etaria==7 & etnia==1 /*c71*/
svy: tab obeso if sexo==0 & etaria==7 & etnia==2 /*c72*/
svy: tab obeso if sexo==0 & etaria==7 & etnia==3 /*c73*/
svy: tab obeso if sexo==0 & etaria==7 & etnia==4 /*c74*/
svy: tab obeso if sexo==0 & etaria==7 & etnia==5 /*c75*/

/* AVC */

/* mulheres */
svy: tab avc if sexo==1 & etaria==1 & etnia==1 /*c11*/
svy: tab avc if sexo==1 & etaria==1 & etnia==2 /*c12*/
svy: tab avc if sexo==1 & etaria==1 & etnia==3 /*c13*/
svy: tab avc if sexo==1 & etaria==1 & etnia==4 /*c14*/
svy: tab avc if sexo==1 & etaria==1 & etnia==5 /*c15*/

svy: tab avc if sexo==1 & etaria==2 & etnia==1 /*c21*/
svy: tab avc if sexo==1 & etaria==2 & etnia==2 /*c22*/
svy: tab avc if sexo==1 & etaria==2 & etnia==3 /*c23*/
svy: tab avc if sexo==1 & etaria==2 & etnia==4 /*c24*/
svy: tab avc if sexo==1 & etaria==2 & etnia==5 /*c25*/

svy: tab avc if sexo==1 & etaria==3 & etnia==1 /*c31*/
svy: tab avc if sexo==1 & etaria==3 & etnia==2 /*c32*/
svy: tab avc if sexo==1 & etaria==3 & etnia==3 /*c33*/
svy: tab avc if sexo==1 & etaria==3 & etnia==4 /*c34*/
svy: tab avc if sexo==1 & etaria==3 & etnia==5 /*c35*/

svy: tab avc if sexo==1 & etaria==4 & etnia==1 /*c41*/
svy: tab avc if sexo==1 & etaria==4 & etnia==2 /*c42*/
svy: tab avc if sexo==1 & etaria==4 & etnia==3 /*c43*/
svy: tab avc if sexo==1 & etaria==4 & etnia==4 /*c44*/
svy: tab avc if sexo==1 & etaria==4 & etnia==5 /*c45*/

svy: tab avc if sexo==1 & etaria==5 & etnia==1 /*c51*/
svy: tab avc if sexo==1 & etaria==5 & etnia==2 /*c52*/
svy: tab avc if sexo==1 & etaria==5 & etnia==3 /*c53*/
svy: tab avc if sexo==1 & etaria==5 & etnia==4 /*c54*/
svy: tab avc if sexo==1 & etaria==5 & etnia==5 /*c55*/

svy: tab avc if sexo==1 & etaria==6 & etnia==1 /*c61*/
svy: tab avc if sexo==1 & etaria==6 & etnia==2 /*c62*/
svy: tab avc if sexo==1 & etaria==6 & etnia==3 /*c63*/
svy: tab avc if sexo==1 & etaria==6 & etnia==4 /*c64*/
svy: tab avc if sexo==1 & etaria==6 & etnia==5 /*c65*/

svy: tab avc if sexo==1 & etaria==7 & etnia==1 /*c71*/
svy: tab avc if sexo==1 & etaria==7 & etnia==2 /*c72*/
svy: tab avc if sexo==1 & etaria==7 & etnia==3 /*c73*/
svy: tab avc if sexo==1 & etaria==7 & etnia==4 /*c74*/
svy: tab avc if sexo==1 & etaria==7 & etnia==5 /*c75*/

/*homens*/
svy: tab avc if sexo==0 & etaria==1 & etnia==1 /*c11*/
svy: tab avc if sexo==0 & etaria==1 & etnia==2 /*c12*/
svy: tab avc if sexo==0 & etaria==1 & etnia==3 /*c13*/
svy: tab avc if sexo==0 & etaria==1 & etnia==4 /*c14*/
svy: tab avc if sexo==0 & etaria==1 & etnia==5 /*c15*/

svy: tab avc if sexo==0 & etaria==2 & etnia==1 /*c21*/
svy: tab avc if sexo==0 & etaria==2 & etnia==2 /*c22*/
svy: tab avc if sexo==0 & etaria==2 & etnia==3 /*c23*/
svy: tab avc if sexo==0 & etaria==2 & etnia==4 /*c24*/
svy: tab avc if sexo==0 & etaria==2 & etnia==5 /*c25*/

svy: tab avc if sexo==0 & etaria==3 & etnia==1 /*c31*/
svy: tab avc if sexo==0 & etaria==3 & etnia==2 /*c32*/
svy: tab avc if sexo==0 & etaria==3 & etnia==3 /*c33*/
svy: tab avc if sexo==0 & etaria==3 & etnia==4 /*c34*/
svy: tab avc if sexo==0 & etaria==3 & etnia==5 /*c35*/

svy: tab avc if sexo==0 & etaria==4 & etnia==1 /*c41*/
svy: tab avc if sexo==0 & etaria==4 & etnia==2 /*c42*/
svy: tab avc if sexo==0 & etaria==4 & etnia==3 /*c43*/
svy: tab avc if sexo==0 & etaria==4 & etnia==4 /*c44*/
svy: tab avc if sexo==0 & etaria==4 & etnia==5 /*c45*/

svy: tab avc if sexo==0 & etaria==5 & etnia==1 /*c51*/
svy: tab avc if sexo==0 & etaria==5 & etnia==2 /*c52*/
svy: tab avc if sexo==0 & etaria==5 & etnia==3 /*c53*/
svy: tab avc if sexo==0 & etaria==5 & etnia==4 /*c54*/
svy: tab avc if sexo==0 & etaria==5 & etnia==5 /*c55*/

svy: tab avc if sexo==0 & etaria==6 & etnia==1 /*c61*/
svy: tab avc if sexo==0 & etaria==6 & etnia==2 /*c62*/
svy: tab avc if sexo==0 & etaria==6 & etnia==3 /*c63*/
svy: tab avc if sexo==0 & etaria==6 & etnia==4 /*c64*/
svy: tab avc if sexo==0 & etaria==6 & etnia==5 /*c65*/

svy: tab avc if sexo==0 & etaria==7 & etnia==1 /*c71*/
svy: tab avc if sexo==0 & etaria==7 & etnia==2 /*c72*/
svy: tab avc if sexo==0 & etaria==7 & etnia==3 /*c73*/
svy: tab avc if sexo==0 & etaria==7 & etnia==4 /*c74*/
svy: tab avc if sexo==0 & etaria==7 & etnia==5 /*c75*/

/* Doença coronariana */

/* mulheres */
svy: tab card if sexo==1 & etaria==1 & etnia==1 /*c11*/
svy: tab card if sexo==1 & etaria==1 & etnia==2 /*c12*/
svy: tab card if sexo==1 & etaria==1 & etnia==3 /*c13*/
svy: tab card if sexo==1 & etaria==1 & etnia==4 /*c14*/
svy: tab card if sexo==1 & etaria==1 & etnia==5 /*c15*/

svy: tab card if sexo==1 & etaria==2 & etnia==1 /*c21*/
svy: tab card if sexo==1 & etaria==2 & etnia==2 /*c22*/
svy: tab card if sexo==1 & etaria==2 & etnia==3 /*c23*/
svy: tab card if sexo==1 & etaria==2 & etnia==4 /*c24*/
svy: tab card if sexo==1 & etaria==2 & etnia==5 /*c25*/

svy: tab card if sexo==1 & etaria==3 & etnia==1 /*c31*/
svy: tab card if sexo==1 & etaria==3 & etnia==2 /*c32*/
svy: tab card if sexo==1 & etaria==3 & etnia==3 /*c33*/
svy: tab card if sexo==1 & etaria==3 & etnia==4 /*c34*/
svy: tab card if sexo==1 & etaria==3 & etnia==5 /*c35*/

svy: tab card if sexo==1 & etaria==4 & etnia==1 /*c41*/
svy: tab card if sexo==1 & etaria==4 & etnia==2 /*c42*/
svy: tab card if sexo==1 & etaria==4 & etnia==3 /*c43*/
svy: tab card if sexo==1 & etaria==4 & etnia==4 /*c44*/
svy: tab card if sexo==1 & etaria==4 & etnia==5 /*c45*/

svy: tab card if sexo==1 & etaria==5 & etnia==1 /*c51*/
svy: tab card if sexo==1 & etaria==5 & etnia==2 /*c52*/
svy: tab card if sexo==1 & etaria==5 & etnia==3 /*c53*/
svy: tab card if sexo==1 & etaria==5 & etnia==4 /*c54*/
svy: tab card if sexo==1 & etaria==5 & etnia==5 /*c55*/

svy: tab card if sexo==1 & etaria==6 & etnia==1 /*c61*/
svy: tab card if sexo==1 & etaria==6 & etnia==2 /*c62*/
svy: tab card if sexo==1 & etaria==6 & etnia==3 /*c63*/
svy: tab card if sexo==1 & etaria==6 & etnia==4 /*c64*/
svy: tab card if sexo==1 & etaria==6 & etnia==5 /*c65*/

svy: tab card if sexo==1 & etaria==7 & etnia==1 /*c71*/
svy: tab card if sexo==1 & etaria==7 & etnia==2 /*c72*/
svy: tab card if sexo==1 & etaria==7 & etnia==3 /*c73*/
svy: tab card if sexo==1 & etaria==7 & etnia==4 /*c74*/
svy: tab card if sexo==1 & etaria==7 & etnia==5 /*c75*/

/*homens*/
svy: tab card if sexo==0 & etaria==1 & etnia==1 /*c11*/
svy: tab card if sexo==0 & etaria==1 & etnia==2 /*c12*/
svy: tab card if sexo==0 & etaria==1 & etnia==3 /*c13*/
svy: tab card if sexo==0 & etaria==1 & etnia==4 /*c14*/
svy: tab card if sexo==0 & etaria==1 & etnia==5 /*c15*/

svy: tab card if sexo==0 & etaria==2 & etnia==1 /*c21*/
svy: tab card if sexo==0 & etaria==2 & etnia==2 /*c22*/
svy: tab card if sexo==0 & etaria==2 & etnia==3 /*c23*/
svy: tab card if sexo==0 & etaria==2 & etnia==4 /*c24*/
svy: tab card if sexo==0 & etaria==2 & etnia==5 /*c25*/

svy: tab card if sexo==0 & etaria==3 & etnia==1 /*c31*/
svy: tab card if sexo==0 & etaria==3 & etnia==2 /*c32*/
svy: tab card if sexo==0 & etaria==3 & etnia==3 /*c33*/
svy: tab card if sexo==0 & etaria==3 & etnia==4 /*c34*/
svy: tab card if sexo==0 & etaria==3 & etnia==5 /*c35*/

svy: tab card if sexo==0 & etaria==4 & etnia==1 /*c41*/
svy: tab card if sexo==0 & etaria==4 & etnia==2 /*c42*/
svy: tab card if sexo==0 & etaria==4 & etnia==3 /*c43*/
svy: tab card if sexo==0 & etaria==4 & etnia==4 /*c44*/
svy: tab card if sexo==0 & etaria==4 & etnia==5 /*c45*/

svy: tab card if sexo==0 & etaria==5 & etnia==1 /*c51*/
svy: tab card if sexo==0 & etaria==5 & etnia==2 /*c52*/
svy: tab card if sexo==0 & etaria==5 & etnia==3 /*c53*/
svy: tab card if sexo==0 & etaria==5 & etnia==4 /*c54*/
svy: tab card if sexo==0 & etaria==5 & etnia==5 /*c55*/

svy: tab card if sexo==0 & etaria==6 & etnia==1 /*c61*/
svy: tab card if sexo==0 & etaria==6 & etnia==2 /*c62*/
svy: tab card if sexo==0 & etaria==6 & etnia==3 /*c63*/
svy: tab card if sexo==0 & etaria==6 & etnia==4 /*c64*/
svy: tab card if sexo==0 & etaria==6 & etnia==5 /*c65*/

svy: tab card if sexo==0 & etaria==7 & etnia==1 /*c71*/
svy: tab card if sexo==0 & etaria==7 & etnia==2 /*c72*/
svy: tab card if sexo==0 & etaria==7 & etnia==3 /*c73*/
svy: tab card if sexo==0 & etaria==7 & etnia==4 /*c74*/
svy: tab card if sexo==0 & etaria==7 & etnia==5 /*c75*/


save, replace
clear all
