#include "totvs.ch"
#include "protheus.ch"
#include "topconn.ch"

/**
 * PPE8973
 *
 * Rotina que executa ponto de entrada Q100GAUD_PE para verificar criaçã da auditoria
 *
 * @author Carlos Daniel
 * @since 19/08/2025
 * @version 1.0.0
 */
User Function PPE8973()

	Local aArea   := GetArea()
	Local cNumAud := QUB->QUB_NUMAUD
	Local cCodIn  := QUB->QUB_XCODIN
	Local cTpAud  := QUB->QUB_XTPAUD
	Local cSeqAud := QUB->QUB_XSEQAU
	Local lExiste := .F.

	If (INCLUI)
		lExiste := ExistCod(cCodIn, cTpAud, cSeqAud)
		If lExiste
			FWMsgRun(, {|oSay| AlterCod(oSay, cNumAud,cTpAud) }, "Verificando", "Criando código inteligente")
		EndIf
	EndIf
	RestArea(aArea)

Return Nil

/*/
	Função que ira ficar por conta de verificar a existência de um código inteligente na tabela QUB
/*/
Static Function ExistCod(cCodIn, cTpAud, cSeqAud)

	Local cQuery  := ""

	cQuery := ""
	cQuery += " SELECT 1 AS EXISTE "                          + CRLF
	cQuery += " FROM " + RetSqlName("QUB") + " QUB "          + CRLF
	cQuery += " WHERE QUB.D_E_L_E_T_ <> '*' "                 + CRLF
	cQuery += "   AND QUB.QUB_XCODIN = '" + cCodIn            + "' " + CRLF
	cQuery += "   AND QUB.QUB_XTPAUD = '" + cTpAud            + "' " + CRLF
	cQuery += "   AND QUB.QUB_XSEQAU = '" + cSeqAud           + "' " + CRLF
	cQuery += "   AND QUB.QUB_FILIAL = '" + FWxFilial("QUB")  + "' "

	TCQuery cQuery NEW ALIAS "QRY"

	If !EOF()
		lExiste := .T.
	EndIf
	QRY->(DbCloseArea())
Return lExiste


/*/
	Função que irá alterar caso existe codigo inteligente na tabela QUB
/*/
Static Function AlterCod(oSay, cNumAud,cTpAud)

	Local aTpAud   		:= {{"A", "SGQ-IN"}, {"B", "SGQ-EX"}, {"C", "SGA"}, {"D", "DQF"}, {"E", "PROC"}}
	Local i
	Local cPrefix 		:= ""
	Local cAno    		:= StrZero(Year(Date()), 4)
	Local cQueryQUB 	:= ""

	For i := 1 To Len(aTpAud)
		If aTpAud[i, 1] == cTpAud
			cPrefix := aTpAud[i, 2]
			Exit
		EndIf
	Next

	cQueryQUB += "SELECT MAX(QUB_XSEQAU) AS ULT_SEQ FROM " + RetSqlName("QUB") + " " + CRLF
	cQueryQUB += "WHERE QUB_XTPAUD = '" + cTpAud + "' " + CRLF
	cQueryQUB += "AND QUB_XCODIN LIKE '%/" + cAno + "%' " + CRLF
	cQueryQUB += "AND D_E_L_E_T_ = ' '" + CRLF
	cQueryQUB += "AND QUB_FILIAL = '" + FWxFilial("QUB") + "' " + CRLF

	TCQuery cQueryQUB New Alias "QRY_QUB"

	If !QRY_QUB->(EoF())
		nUltSeq := Val(AllTrim(IIF(Empty(QRY_QUB->ULT_SEQ), "0", QRY_QUB->ULT_SEQ)))
	EndIf
	QRY_QUB->(DbCloseArea())


	cNextSeq := StrZero(nUltSeq, 3)
	cCodIn := cPrefix + "-" + cNextSeq + "/" + cAno

	Sleep(1000)

	DbSelectArea('QUB')
	QUB->(DbSetOrder(1))
	If QUB->(MsSeek(FWxFilial('QUB') + cNumAud))
		If RecLock('QUB',.F.)
			QUB->QUB_XTPAUD := cTpAud
			QUB->QUB_XSEQAU := cNextSeq
			QUB->QUB_XCODIN := cCodIn
			QUB->(MsUnlock())
		EndIf
	EndIf
	QUB->(DbCloseArea())
Return
