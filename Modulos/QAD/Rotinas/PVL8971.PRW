#include "totvs.ch"
#include "protheus.ch"
#include "topconn.ch"


/*/{Protheus.doc} PVL8971
 Geração de código inteligente com sequência e ano atual para auditoria
 Formato final: PREFIXO-SEQUÊNCIA/ANO (ex: SGQ-IN-001/2025)
@author Carlos
@since 18/07/2025
@version 1.3.0
/*/
User Function PVL8971(cTipo, cTable)
	Local aAreas   		:= Lj7GetArea({"QAA","QUA","QUB"})
	Local cTpAud   		:= AllTrim(cTipo)
	Local cPrefix  		:= ""
	Local cNextSeq 		:= "001"
	Local cAno     		:= StrZero(Year(Date()), 4)
	Local cCodIn   		:= ""
	Local cQueryQUB   := ""
	Local nUltSeq  		:= 0
	Local aTpAud   		:= {{"A", "SGQ-IN"}, {"B", "SGQ-EX"}, {"C", "SGA"}, {"D", "DQF"}, {"E", "PROC"}}
	Local i
	Public _lCodGer   := .T.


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


	If(INCLUI)
		nUltSeq++
		cNextSeq := StrZero(nUltSeq, 3)
		cCodIn := cPrefix + "-" + cNextSeq + "/" + cAno
	EndIf

	M->QUB_XSEQAU := cNextSeq
	M->QUB_XCODIN := cCodIn

	Lj7RestArea(aAreas)
Return .T.
