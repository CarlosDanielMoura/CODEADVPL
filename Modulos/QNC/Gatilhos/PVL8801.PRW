#include "totvs.ch"
#include "protheus.ch"
#include "topconn.ch"

/*/{Protheus.doc} PVL8801
 Geração de código inteligente com sequência e ano atual para NÃO CONFORMIDADE
 Formato final: PREFIXO-SEQUÊNCIA/ANO (ex: SGQ-IN-001/2025)
 Correção: uso de LockByName como mutex para evitar duplicidade em concorrência
@author Carlos
@since 12/08/2025
@version 1.5.0
/*/
User Function PVL8801()
	Local aArea   		:= GetArea()
	Local cTpNC   		:= AllTrim(M->QI2_XTPNC)
	Local cPrefix  		:= ""
	Local cAno     		:= StrZero(Year(Date()), 4)
	Local cCodIn   		:= ""
	Local cQueryQI2   := ""
	Local nUltSeq  		:= 0
	Local nNextSeq 		:= 1
	Local i
	Local cPais       := Space(3)
	Local cConteudo   := ""
	Local cForn 			:= M->QI2_CODFOR
	Local cLoja       := M->QI2_LOJFOR
	Local lAchou      := .F.
	Local cLockKey    := ""
	Local lLocked     := .F.
	Local aTpNC   		:= {{"1", "AUDITP"}, {"2", "CP"}, {"3", "CLAIM"}, {"4", "DQF"}, {"5", "KDQR"},;
		{"6","RNCF"} , {"7","SGA"},{"8","SGQ-EX"} , {"9","SGQ-IN"} , {"10","8D"} , {"11","OUT"},;
		{"12", "RNCF-G"}}

	DbSelectArea("QI2")
	QI2->(DbSetOrder(2))
	If QI2->(MsSeek(FwXFilial("QI2") + AvKey(M->QI2_FNC, 'QI2_FNC') + AvKey(M->QI2_REV, "QI2_REV") ))
		IF(M->QI2_XTPNC == QI2->QI2_XTPNC)
			M->QI2_XSEQ   := QI2->QI2_XSEQ
			M->QI2_XCODIN := QI2->QI2_XCODIN
			RestArea(aArea)
			Return .T.
		EndIf
	EndIf

	For i := 1 To Len(aTpNC)
		If aTpNC[i, 1] == cTpNC
			cPrefix := aTpNC[i, 2]
			Exit
		EndIf
	Next

	// ===== NOVO: trava lógica por tipo+filial+ano, evita 2 usuários calcularem juntos =====
	cLockKey := "PVL8801_" + FwXFilial("QI2") + "_" + cTpNC + "_" + cAno
	lLocked  := LockByName(cLockKey, .T., .T.)

	If !lLocked
		FWAlertInfo("Outro usuário está gerando um código no momento, aguarde e tente novamente.", "Atenção")
		RestArea(aArea)
		Return .F.
	EndIf

	// A partir daqui, só um usuário por vez executa este trecho para o mesmo tipo/ano
	cQueryQI2 += "SELECT MAX(QI2_XSEQ) AS ULT_SEQ FROM " + RetSqlName("QI2") + " " + CRLF
	cQueryQI2 += "WHERE QI2_XTPNC = '" + cTpNC + "' "  + CRLF
	cQueryQI2 += "  AND QI2_FILIAL = '" + FwXFilial("QI2") + "' "  + CRLF
	If(cTpNC != "3")
		cQueryQI2 += "  AND QI2_XCODIN LIKE '%/" + cAno + "%' " + CRLF
	EndIf
	cQueryQI2 += "  AND D_E_L_E_T_ = ' '" + CRLF

	TCQuery cQueryQI2 New Alias "QRY_QI2"

	If !QRY_QI2->(EoF())
		If !Empty(QRY_QI2->ULT_SEQ)
			nUltSeq := Val(AllTrim(IIF(Empty(QRY_QI2->ULT_SEQ), "0", QRY_QI2->ULT_SEQ)))
			nUltSeq++
		Else
			nUltSeq := nNextSeq
		EndIf
	EndIf

	QRY_QI2->(DbCloseArea())

	If(cTpNC == "3")
		nNextSeq := nUltSeq
		cCodIn   := "C" + StrZero(nNextSeq, 7)

	ElseIf(cTpNC == "5")
		If (Empty(M->QI2_CODFOR))
			FWAlertWarning("Atenção: Selecione um fornecedor na aba RNCF / KDQR / Claim para gerar o código inteligente do tipo KDQR.", "Atenção código inteligente")
			UnLockByName(cLockKey, .T., .T.)
			RestArea(aArea)
			Return .F.
		Else
			DbSelectArea('SA2')
			SA2->(DbSetOrder(1))
			If SA2->(DbSeek(FwXFilial('SA2') + cForn + cLoja))
				cPais  := SA2->A2_PAIS
				lAchou := .T.
			Else
				FWAlertInfo("Fornecedor não encontrado", "Atenção")
			EndIf
			SA2->(DbCloseArea())
		EndIf

	Else
		nNextSeq := nUltSeq
		cCodIn   := cPrefix + "-" + StrZero(nNextSeq, 4) + "/" + cAno

	EndIf

	If (lAchou)
		If (cPais == '399')
			If FWSX6Util():ExistsParam("HP_KDQRPAR")
				cConteudo := GetMV("HP_KDQRPAR")
				nNextSeq  := Val(SubStr(cConteudo, 6, 4))
				nNextSeq  := IIF(nNextSeq % 2 == 0, nNextSeq + 2, nNextSeq)
				cCodIn    := cPrefix + "-" + StrZero(nNextSeq, 4) + "/" + cAno
				PUTMV("HP_KDQRPAR", cCodIn)
			Else
				FWAlertInfo("Parâmetros HP_KDQRPAR não encontrado!", "Atenção")
			EndIf
		ElseIf (cPais == '776')
			If FWSX6Util():ExistsParam("HP_KDQRIMP")
				cConteudo := GetMV("HP_KDQRIMP")
				nNextSeq  := Val(SubStr(cConteudo, 6, 4))
				nNextSeq  := IIF(nNextSeq % 2 != 0, nNextSeq + 2, nNextSeq)
				cCodIn    := cPrefix + "-" + StrZero(nNextSeq, 4) + "/" + cAno
				PUTMV("HP_KDQRIMP", cCodIn)
			Else
				FWAlertInfo("Parâmetros HP_KDQRIMP não encontrado!", "Atenção")
			EndIf
		EndIf
	EndIf

	M->QI2_XSEQ   := StrZero(nNextSeq, 7)
	M->QI2_XCODIN := cCodIn

	// ===== Libera o lock ao final =====
	UnLockByName(cLockKey, .T., .T.)

	RestArea(aArea)
Return .T.
