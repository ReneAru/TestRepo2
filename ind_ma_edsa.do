clear all
set more off
version 17

*-----------------------------------------------------------------------------*
*																			  *
*		  						FUNDACIÓN ARU								  *
*																	          *
*-----------------------------------------------------------------------------*

**	PROYECTO:					Indicadores SAE UNFPA 2026
**  IDENTIFICADOR:				ind_ma_edsa.do
**  FECHA DE CREACION: 			25.03.2026
**	ULTIMO EN MODIFICAR: 		Rocio Aruquipa (raruquipa@ucb.edu.bo)
**	FECHA DE MODIFICACION: 		03.2026
** 	DATOS DE ENTRADA: 			EDSA2023_Mujer.dta
** 	DATOS DE SALIDA:			ind_ma_edsa.dta

**	OBJETIVO DO-FILE:			Construcción de indicador: Métodos anticonceptivos

*-----------------------------------------------------------------------------*

	*** Directorio

	if ("`c(username)'" == "Alvaro") { // Usuario 1

		global path		""
		
	}
	
	if ("`c(username)'" == "ARU-ROCIO") { // R. Aruquipa (Windows)

		global path	"C:\Users\ARU-ROCIO\Desktop\FUNDACION_ARU_RA\2026\UNFPA\SAE indicators\DataWork"
		
		global in 		"$path\_data"
*		global temp 	"$path\_temp"
*		global log 		"$path\_log\"
		global out		"$path\_out"
		global do		"$path\_!code"
*		global gph		"$path\_gph"
		global tbl		"$path\_out\_tbl"
	}
	
	if ("`c(username)'" == "rocioaruquipa") { // R. Aruquipa (Mac)

		global path	"/Users/rocioaruquipa/Desktop/ARU/2026/UNFPA/SAE indicators/DataWork/"
		
		global in 		"$path/_data"
*		global temp 	"$path/_temp"
*		global log 		"$path/_log/"
		global out		"$path/_out"
		global do		"$path/_!code"
*		global gph		"$path/_gph"
		global tbl		"$path/_out/_tbl"
	}


*==============================================================================*
* 1. Importación de base de datos y definición del diseño muestral
*==============================================================================*

use "$in/EDSA2023_Mujer.dta", clear

svyset upm [pweight=ponderadorm], psu(upm) strata(estrato)

merge 1:1 folio nro using "$in/EDSA2023_Hogar.dta"

*** Miembros del hogar 

gen m = 1 if inrange(hs01_0005,1,11)
egen mh = total(m), by(folio)

keep if _merge==3

drop _merge

merge m:1 folio using "$in/EDSA2023_Vivienda.dta"

keep if _merge==3

drop _merge

*==============================================================================*
* 2. Variables auxiliares
*==============================================================================*

* Mujeres en edad reproductiva
gen mr = (inrange(ms01_0101a,15,49))

* Mujeres casadas o en unión
gen mu = (inlist(ms06_0601,1,2,3))

* Mujeres activas sexualmente
*recode ms06_0613_3 (999=.)
gen msa = . 
replace msa = 1 if (inlist(ms06_0601,4) & (ms06_0613_1<=30 & ms06_0613_2==. & ms06_0613_3==.))
replace msa = 1 if (inlist(ms06_0601,4) & (ms06_0613_1==.  & ms06_0613_2<=4 & ms06_0613_3==.))
replace msa = 1 if (inlist(ms06_0601,4) & (ms06_0613_1==.  & ms06_0613_2==. & ms06_0613_3==1))

* Mujeres entre 20 y 24 años 
gen m2024 = (inrange(ms01_0101a,20,24))

* Identificador auxiliar 
gen folio2 = folio +string(nro)

* Grupos de edad
gen g_edad = .
replace g_edad = 1 if inrange(ms01_0101a, 15, 19)
replace g_edad = 2 if inrange(ms01_0101a, 20, 24)
replace g_edad = 3 if inrange(ms01_0101a, 25, 29)
replace g_edad = 4 if inrange(ms01_0101a, 30, 34)
replace g_edad = 5 if inrange(ms01_0101a, 35, 39)
replace g_edad = 6 if inrange(ms01_0101a, 40, 44)
replace g_edad = 7 if inrange(ms01_0101a, 45, 49)

* Identificación indígena
recode ms01_0108 (2 3 = 0 "No") (1 = 1 "Si"), gen(i_indigena) label(i_indigena)

* Nivel educativo general 
label define educ 0 "Ninguno" 1 "Primaria" 2 "Secundaria" 3 "Superior"
label values niv_ed_g educ

* Nivel de educación detallado 
label define educ_d 0 "Ninguno" 1 "Primaria incompleta" 2 "Primaria completa" 3 "Secundaria incompleta" 4 "Secundaria completa" 5 "Superior"
label values niv_ed educ_d
  
* Número de hijos vivos
egen t_hijos = rowtotal(ms02_0203_1 ms02_0203_2 ms02_0205_1 ms02_0205_2 ms02_0207_1 ms02_0207_2) 

* Tipo de unión 
recode ms06_0601 (1 = 1 "Casada") (2 3 = 2 "Unión"), gen(t_union) label(t_union)

* Analfabetismo
recode hs02_0022 (1 = 0 "No") (2 = 1 "Si"), gen(analf) label(analf)

* Seguro de salud 
egen s_salud = anymatch(hs03_0029_A hs03_0029_B hs03_0029_C), v(1)

gen t_salud = . 
replace t_salud = 0 if hs03_0029_A==. & hs03_0029_B==. & hs03_0029_C==.
replace t_salud = 1 if hs03_0029_A==1
replace t_salud = 2 if hs03_0029_B==1 | hs03_0029_C==1 

* Indice de hacinamiento 

*==============================================================================*
* 3. Construcción de indicadores
*==============================================================================*

* 3.1 Uso de métodos anticonceptivos 

egen ind_ma = anymatch(ms03_0313_A ms03_0313_B ms03_0313_C ms03_0313_D ms03_0313_E ms03_0313_F ms03_0313_G ms03_0313_H ms03_0313_I ms03_0313_J ms03_0313_K ms03_0313_L ms03_0313_M ms03_0313_X), values(1)

replace ind_ma = . if ms03_0313_A==. & ms03_0313_B==. & ms03_0313_C==. & ms03_0313_D==. & ms03_0313_E==. & ms03_0313_F==. & ms03_0313_G==. & ms03_0313_H==. & ms03_0313_I==. & ms03_0313_J==. & ms03_0313_K==. & ms03_0313_L==. & ms03_0313_M==. & ms03_0313_X==. & ms03_0312==1
exit
*==============================================================================*
* 4. Construcción de tablas 
*==============================================================================*

* 4.1 Uso de métodos anticonceptivos 

tab departamento ind_ma if mr==1 & mu==1, m
tab departamento ind_ma if mr==1 & mu==1, m row nofreq
tab departamento ind_ma [iw=ponderadorm] if mr==1 & mu==1, m row nofreq

svy: prop ind_ma if mr==1 & (mu==1 | msa==1)
estat cv
svy: prop ind_ma if mr==1 & (mu==1 | msa==1), over(departamento)
estat cv
svy: prop ind_ma if mr==1 & mu==1
estat cv
svy: prop ind_ma if mr==1 & mu==1, over(departamento)
estat cv

*==============================================================================*
* 5. Modelación inicial 
*==============================================================================*

* Mantener mujeres en edad reproductiva 
keep if mr==1 & mu==1

*------------------------------------ Area ------------------------------------*

fre area

logit ind_ma i.area
margins, dydx(*)

*--- significativa
*--- Pseudo R2 = 0.0014

*-------------------------------- Departamento --------------------------------*

fre departamento

logit ind_ma b4.departamento
margins, dydx(*)

*--- significativa
*--- Pseudo R2 = 0.0181

*----------------------------------- Región -----------------------------------*

fre region

logit ind_ma i.region
margins, dydx(*)

*--- significativa
*--- Pseudo R2 = 0.0152

*------------------------------- Grupo de edad --------------------------------*

fre g_edad

logit ind_ma i.g_edad
margins, dydx(*)

*--- significativa
*--- Pseudo R2 = 0.0202

*-------------------------- Identificación indígena ---------------------------*

fre i_indigena

logit ind_ma i.i_indigena
margins, dydx(*)

*--- significativa
*--- Pseudo R2 = 0.0020

*------------------------------ Nivel educativo -------------------------------*

fre niv_ed_g

logit ind_ma b3.niv_ed_g
margins, dydx(*)

*--- significativa
*--- Pseudo R2 = 0.0110

*-------------------------- # de hijos nacidos vivos --------------------------*

histogram t_hijos

logit ind_ma t_hijos
margins, dydx(*)

*--- significativa
*--- Pseudo R2 = 0.0008

*----------------------------------- Trabaja ----------------------------------*

fre condact_m

logit ind_ma i.condact_m
margins, dydx(*)

*--- significativa
*--- Pseudo R2 = 0.0010

/*
*-------------------------------- Tipo de unión -------------------------------*

fre t_union

logit ind_ma i.t_union
margins, dydx(*)

*--- significativa
*--- Pseudo R2 = 0.0017
*/

*------------------------------- Analfabetismo --------------------------------*

fre analf

logit ind_ma i.analf
margins, dydx(*)

*--- significativa
*--- Pseudo R2 = 0.0012

*------------------------ Acceso a servicios de salud -------------------------*

fre s_salud

logit ind_ma i.s_salud
margins, dydx(*)

*--- significativa
*--- Pseudo R2 = 0.0024

*------------------------- Tipo de servicios de salud -------------------------*

fre t_salud

logit ind_ma i.t_salud
margins, dydx(*)

*--- no significativa

*------------------------ Número de miembros del hogar ------------------------*

histogram mh

logit ind_ma mh
margins, dydx(*)

*--- no significativa

*---------------------- Indice de hacinamiento del hogar ----------------------*

*----------------------------- Materiales de pisos ----------------------------*

*---------------------------- Materiales de paredes ---------------------------*

*------------------------------ Acceso a servicios ----------------------------*

*------------------------------- Acceso a activos -----------------------------*



*------------------------------- Combinaciones --------------------------------*

logit ind_ma i.area b4.departamento
logit ind_ma i.area b4.departamento i.g_edad 
logit ind_ma i.area b4.departamento i.g_edad b3.niv_ed_g 
logit ind_ma i.area b4.departamento i.g_edad t_hijos 
logit ind_ma i.area b4.departamento i.g_edad t_hijos i.condact_m
logit ind_ma i.area b4.departamento i.g_edad b3.niv_ed_g t_hijos i.condact_m

logit ind_ma i.area b4.departamento i.g_edad t_hijos i.condact_m
logit ind_ma i.area b4.departamento b3.niv_ed_g t_hijos i.condact_m

margins, dydx(*)



logit ind_ma i.area b4.departamento  

//no se si esta bien

logit ind_ma i.area b4.departamentov2

casdgaggasgasdgadgsa

branch version
