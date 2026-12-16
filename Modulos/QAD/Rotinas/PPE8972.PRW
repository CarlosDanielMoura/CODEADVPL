#include "totvs.ch"
#include "protheus.ch"
#include "topconn.ch"

/**
 * PPE8972
 *
 * Ponto de entrada que executa a função U_PPE8972, para realizar a inserção de codigos inteligentes na auditoria
 *
 * @author Carlos Daniel
 * @since 12/08/2025
 * @version 1.0.0
 */
User Function PPE8972()
	Local cCodAud 	:= AvKey(QUA->QUA_NUMAUD,'QUB_NUMAUD')
	Local cTpAud 		:= AvKey(QUA->QUA_XTPAUD,'QUB_XTPAUD')
	Local cCodIn  	:= " "
	Local cAno    	:= StrZero(Year(Date()), 4)
	Local aTpAud   	:= {{"A", "SGQ-IN"}, {"B", "SGQ-EX"}, {"C", "SGA"}, {"D", "DQF"}, {"E", "PROC"}}
	Local i
	Local cQueryQUB := ""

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

	nUltSeq++
	cNextSeq 	:= StrZero(nUltSeq, 3)
	cCodIn 		:= cPrefix + "-" + cNextSeq + "/" + cAno


	DbSelectArea('QUA')
	QUA->(DbSetOrder(3))
	If QUA->(MsSeek(FWxFilial('QUA') + cCodAud))
		If RecLock('QUA',.F.)
			QUA->QUA_XTPAUD := cTpAud
			QUA->QUA_XSEQAU := cNextSeq
			QUA->QUA_XCODIN := cCodIn
			QUA->(MsUnlock())
		EndIf
	EndIf

	DbSelectArea('QUB')
	QUB->(DbSetOrder(1))
	If QUB->(MsSeek(FWxFilial('QUB') + cCodAud))
		If RecLock('QUB',.F.)
			QUB->QUB_XTPAUD := cTpAud
			QUB->QUB_XSEQAU := cNextSeq
			QUB->QUB_XCODIN := cCodIn
			QUB->(MsUnlock())
		EndIf
	EndIf

Return Nil

