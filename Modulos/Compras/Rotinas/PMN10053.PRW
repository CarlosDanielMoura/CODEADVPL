#include "protheus.ch"
#include "totvs.ch"
#include "topconn.ch"

/*/{Protheus.doc} PMN3272
@type user function
@author Carlos Daniel
@since 20/10/2025
@version 1.0.0
/*/
User Function PMN10053()
	Local oGroup1   as Object
	Local oSay2     as Object
	Local oGet2     as Object
	Local oButton1  as Object
	Local oButton2  as Object
	Public cGet2    := SuperGetMV("HP_SERDESP", .F., Space(6))
	Private oDlg    as Object

	DEFINE MSDIALOG oDlg TITLE "Parametrizacao Serie Nota fiscal (Despesa de Importação)" FROM 000,000 TO 200,450 COLORS 0,16777215 PIXEL

	@ 002, 003 GROUP oGroup1 TO 095,225 PROMPT " Parametrizacao" OF oDlg COLOR 0,16777215 PIXEL
	@ 015, 008 SAY oSay2 PROMPT "Serie: " SIZE 035,007 OF oDlg COLORS 0,16777215 PIXEL
	@ 015, 053 MSGET oGet2 VAR cGet2   SIZE 065,010 COLORS 0,16777215 PIXEL OF oDlg  // F3 corrigido


	@ 070, 180 BUTTON oButton2 PROMPT "Cancelar" SIZE 037,012 OF oDlg ACTION oDlg:End() PIXEL
	@ 070, 140 BUTTON oButton1 PROMPT "Salvar" SIZE 037,012 OF oDlg ACTION Salvar(cGet2) PIXEL

	ACTIVATE MSDIALOG oDlg CENTERED

Return


Static Function Salvar(cSerie)



	If Empty(cSerie)
		MsgAlert("Informe a Serie!", "Atencao")
		Return
	EndIf

	if (!Empty( cTpOper ))
		SetMV("HP_SERDESP", cTpOper)
	EndIf


	oDlg:End()
Return
