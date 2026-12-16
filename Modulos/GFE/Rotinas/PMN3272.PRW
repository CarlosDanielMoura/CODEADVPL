#include "protheus.ch"
#include "totvs.ch"
#include "topconn.ch"

/*/{Protheus.doc} PMN3272
@type user function
@author Carlos Daniel
@since 20/10/2025
@version 1.0.0
/*/
User Function PMN3272()
	Local oGroup1   as Object
	Local oSay2     as Object
	Local oGet2     as Object
	Local oButton1  as Object
	Local oButton2  as Object
	Public cGet2   := PadR(SuperGetMV("HPE_DTAOPE", .F., Space(6)), 6)
	Private oDlg    as Object

	DEFINE MSDIALOG oDlg TITLE "Parametrizacao do Produto/Tipo de Operacao DTA" FROM 000,000 TO 200,450 COLORS 0,16777215 PIXEL

	@ 002, 003 GROUP oGroup1 TO 095,225 PROMPT " Parametrizacao" OF oDlg COLOR 0,16777215 PIXEL
	@ 015, 008 SAY oSay2    PROMPT "Tp. Oper: " SIZE 035,007 OF oDlg COLORS 0,16777215 PIXEL
	@ 015, 053 MSGET oGet2  VAR cGet2 PICTURE "@!" F3 "DJ" SIZE 120,010 ;
		COLORS 0,16777215 PIXEL OF oDlg ;
		VALID (cGet2 := PadR(AllTrim(cGet2), 6), .T.)

	@ 070, 180 BUTTON oButton2 PROMPT "Cancelar" SIZE 037,012 OF oDlg ACTION oDlg:End() PIXEL
	@ 070, 140 BUTTON oButton1 PROMPT "Salvar"   SIZE 037,012 OF oDlg ACTION Salvar(cGet2) PIXEL

	ACTIVATE MSDIALOG oDlg CENTERED

Return

Static Function Salvar(cTpOper)

	If Empty(cTpOper)
		MsgAlert("Informe o Tipo de Operacao!", "Atencao")
		Return
	EndIf

	SetMV("HPE_DTAOPE", cTpOper)

	oDlg:End()

Return

#include "protheus.ch"
#include "totvs.ch"
#include "topconn.ch"

/*/{Protheus.doc} PMN3272
@type user function
@author Carlos Daniel
@since 20/10/2025
@version 1.0.0
/*/
User Function PMN3272()
	Local oGroup1   as Object
	Local oSay2     as Object
	Local oGet2     as Object
	Local oButton1  as Object
	Local oButton2  as Object
	Public cGet2   := SuperGetMV("HPE_DTAOPE", .F., Space(6))
	Private oDlg    as Object

	DEFINE MSDIALOG oDlg TITLE "Parametrizacao do Produto/Tipo de Operacao DTA" FROM 000,000 TO 200,450 COLORS 0,16777215 PIXEL

	@ 002, 003 GROUP oGroup1 TO 095,225 PROMPT " Parametrizacao" OF oDlg COLOR 0,16777215 PIXEL
	@ 015, 008 SAY oSay2 PROMPT "Tp. Oper: " SIZE 035,007 OF oDlg COLORS 0,16777215 PIXEL
	@ 015, 053 MSGET oGet2 VAR cGet2 F3 "DJ"  SIZE 065,010 COLORS 0,16777215 PIXEL OF oDlg  // F3 corrigido


	@ 070, 180 BUTTON oButton2 PROMPT "Cancelar" SIZE 037,012 OF oDlg ACTION oDlg:End() PIXEL
	@ 070, 140 BUTTON oButton1 PROMPT "Salvar" SIZE 037,012 OF oDlg ACTION Salvar(cGet2) PIXEL

	ACTIVATE MSDIALOG oDlg CENTERED

Return


Static Function Salvar(cTpOper)



	If Empty(cTpOper)
		MsgAlert("Informe o Tipo de Operacao!", "Atencao")
		Return
	EndIf

	if (!Empty( cTpOper ))
		SetMV("HPE_DTAOPE", cTpOper)
	EndIf


	oDlg:End()
Return
