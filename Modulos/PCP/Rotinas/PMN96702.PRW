#include "totvs.ch"
#include "protheus.ch"
#include "topconn.ch"

/*/{Protheus.doc} PMN96702
	Funação para tela de busca de etiqueta para-brisa
	@type user function
	@author Carlos Daniel
	@since 05/11/2025
	@version 1.0.0
/*/
User Function PMN96702

	Local oGroup1   as Object
	Local oSay2     as Object
	Local oGet2     as Object
	Local oButton1  as Object
	Public cGet2   	:= Space(18)
	Private oDlg    as Object

	DEFINE MSDIALOG oDlg TITLE "Gerar Etiqueta Para-Brisa" FROM 000,000 TO 200,450 COLORS 0,16777215 PIXEL

	@ 002, 003 GROUP oGroup1 TO 095,225 PROMPT "Buscar Etiqueta Para-Brisa" OF oDlg COLOR 0,16777215 PIXEL
	@ 030, 008 SAY oSay2 PROMPT "Chassi:" SIZE 035,007 OF oDlg COLORS 0,16777215 PIXEL
	@ 028, 053 MSGET oGet2 VAR cGet2   SIZE 120,010 COLORS 0,16777215 PIXEL OF oDlg on change GeraEtiqueta(cGet2)


	@ 070, 180 BUTTON oButton1 PROMPT "Fechar" SIZE 037,012 OF oDlg ACTION oDlg:End() PIXEL

	ACTIVATE MSDIALOG oDlg CENTERED




Return

/*
	Função que vai validar a ordem de produto e preencher os campos da tela com os dados do produto
*/
Static Function GeraEtiqueta(cChassi)
	Local cQuery 		:= ""
	Local cZPLGera 	:= ""
	cQuery += "SELECT " + CRLF
	cQuery += "    C2.C2_PRODUTO PRODUTO, " + CRLF
	cQuery += "    C2.C2_XCHASSI CHASSI, " + CRLF
	cQuery += "    C2.C2_XMOTOR  MOTOR, " + CRLF
	cQuery += "    B1.B1_DESC MODELO" + CRLF
	cQuery += "FROM " + RetSqlName("SC2") + " C2 " + CRLF
	cQuery += "INNER JOIN " + RetSqlName("SB1") + " B1 " + CRLF
	cQuery += "    ON B1.B1_COD = C2.C2_PRODUTO " + CRLF
	cQuery += "WHERE " + CRLF
	cQuery += "    RTRIM(C2.C2_XCHASSI) = '" + UPPER(AllTrim(cChassi)) + "' " + CRLF
	cQuery += "    AND C2.D_E_L_E_T_ <> '*' " + CRLF
	cQuery += "    AND C2.C2_XMOTOR <> ' ' " + CRLF
	cQuery += "    AND B1.D_E_L_E_T_ <> '*' " + CRLF
	cQuery += "    AND B1.B1_XVEICUL = 'S' " + CRLF

	TCQUERY cQuery New ALIAS "cQuery"

	If ( cQuery->( EOF() ) )
		FWAlertWarning("Chassi não encontrado", "Atenção")
	Else
		// Preencher os campos da tela com os dados retornados
		cZPLGera := GeraEtq(cQuery->MODELO, cQuery->CHASSI)

		IF(!Empty(cZPLGera))
			MsgRun("Imprimindo Etiqueta", "Imprimindo",{|| PMN96701IMP(cZPLGera)})

			If RecLock('Z45',.T.)
				Z45->Z45_COD 		:= GetSXENum('Z45', 'Z45_COD')
				Z45->Z45_CHASSI := AlLTrim(cQuery->CHASSI)
				Z45->Z45_MODELO := AllTrim(cQuery->MODELO)
				Z45->Z45_SUFIXO := Right(AllTrim(cQuery->CHASSI),5)
				Z45->Z45_USER 	:= UsrRetName(RetCodUsr())
				Z45->Z45_DTIMPR := Date()
				Z45->Z45_FLAIMP := 'S'
				Z45->(MsUnlock())
			EndIf


		Else
			FWAlertWarning("Erro ao gerar etiqueta", "Atenção")
		EndIf

	EndIf

	cQuery->( DbCloseArea() )
Return

Static Function PMN96701IMP(cZPL)

	Local cPorta 				:= "LPT1"
	Local cModelo 			:= "ZEBRA"

	MSCBPRINTER(cModelo, cPorta, , 10, .F.,,,,,,.F.,)
	MSCBChkStatus(.F.)
	MSCBBegin(1, 1, 1)
	MSCBWRITE(cZPL)
	MSCBEnd()
	MSCBClosePrinter()

Return

Static Function GeraEtq(cDesc, cChassi)
	Local cZPL := " "

	cZPL := ;
		'CT~CD,~CC^~CT' + CRLF +;
		'^XA'+ CRLF +;
		'~TA000'+ CRLF +;
		'~JSN'+ CRLF +;
		'^LT0'+ CRLF +;
		'^MNW'+ CRLF +;
		'^MTT'+ CRLF +;
		'^PON'+ CRLF +;
		'^PMN'+ CRLF +;
		'^LH0,0'+ CRLF +;
		'^JMA'+ CRLF +;
		'^PR4,4'+ CRLF +;
		'~SD30'+ CRLF +;
		'^JUS'+ CRLF +;
		'^LRN'+ CRLF +;
		'^CI27'+ CRLF +;
		'^PA0,1,1,0'+ CRLF +;
		'^XZ'+ CRLF +;
		'^XA'+ CRLF +;
		'^MMT'+ CRLF +;
		'^PW911'+ CRLF +;
		'^LL360'+ CRLF +;
		'^LS0'+ CRLF +;
		'^FO38,48^GB721,139,3^FS' + CRLF +;
		'^FO38,48^GB361,139,3^FS' + CRLF +;
<<<<<<< HEAD
		'^FPH,3^FT42,156^A0N,128,136^FH\^CI28^FD' + Right(AllTrim(cChassi), 5) + '^FS^CI27' + CRLF +;
		'^FT533,44^A0N,17,18^FH\^FDMODELO^FS' + CRLF +;
		'^FPH,3^FT403,164^A0N,38,40^FB360,3,0,L,0^FH\^CI28^FD' + UPPER(AllTrim(cDesc)) + '^FS^CI27' + CRLF +;
		'^FO38,221' + CRLF +;
		'^BY2,2,100' + CRLF +;
		'^BCN,100,N,N,N' + CRLF +;
		'^FD' + AllTrim(cChassi) + '^FS' + CRLF +;
		'^FT55,344^A0N,25,30^FD' + AllTrim(cChassi) + '^FS' + CRLF +;
=======
		'^FPH,3^FT91,140^A0N,59,96^FH\^CI28^FD' + Right(AllTrim(cChassi), 5) + '^FS^CI27' + CRLF +;
		'^FT533,68^AAN,18,10^FH\^FDMODELO^FS' + CRLF +;
		'^FPH,3^FT403,121^A0N,27,20^FH\^CI28^FD' + UPPER(AllTrim(cDesc)) + '^FS^CI27' + CRLF +;
		'^FO38,221' + CRLF +;
		'^BY2,2,100' + CRLF +;
		'^BCN,100,Y,N,N' + CRLF +;
		'^FD' + AllTrim(cChassi) + '^FS' + CRLF +;
>>>>>>> GAP_967
		'^FT654,330^BQN,2,5' + CRLF +;
		'^FH\^FDLA,' + UPPER(AllTrim(cChassi)) + '^FS' + CRLF +;
		'^FT685,44^A0N,17,18^FH\^CI28^FD' + DTOC(DATE()) + '^FS^CI27' + CRLF +;
		'^PQ1,0,1,Y' + CRLF +;
		'^XZ'+CRLF

RETURN cZPL




