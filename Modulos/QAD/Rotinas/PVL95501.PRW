#include "totvs.ch"
#include "protheus.ch"
#include "topconn.ch"

/**
 * PVL95501
 *
 * Função criada para atender a demanda de geração de codigo inteligente para a rotina de Check List no modulo de QAD.
 *
 * @author Carlos Daniel
 * @since 17/11/2025
 * @version 1.0.0
 */
User Function PVL95501()
	Local lRet      := .T.
	Local cCodig    := M->QU2_XTPCOD
	Local aTpNC     := {{"1", "SGQ"}, {"2", "SGA"}, {"3", "DQF"}, {"4", "PROC"}}
	Local nX        := 1
	Local cPrefix   := ""

	For nX := 1 To Len(aTpNC)
		If aTpNC[nX, 1] == cCodig
			cPrefix := aTpNC[nX, 2]
			Exit
		EndIf
	Next

	fGeraSeq(cPrefix)

Return lRet


Static Function fGeraSeq(cPrefix)
	Local cQuery    := ""
	Local cSeqProx  := ""
	Local nSeqNum   := 0
	Local nTamPref  := Len(AllTrim(cPrefix))

	cQuery := " SELECT QU2_CHKLST " + CRLF
	cQuery += " FROM " + RetSqlName("QU2") + " QU2 " + CRLF
	cQuery += " WHERE QU2.D_E_L_E_T_ <> '*' " + CRLF
	cQuery += "   AND QU2.QU2_FILIAL = '" + FWxFilial('QU2') + "' " + CRLF
	cQuery += "   AND QU2.QU2_CHKLST LIKE '" + AllTrim(cPrefix) + "%' " + CRLF
	cQuery += " ORDER BY QU2.QU2_CHKLST DESC"

	cQuery := ChangeQuery(cQuery)
	TcQuery cQuery New Alias "QRYSEQ"

	If QRYSEQ->(!Eof())
		// Pega o último código e extrai a parte numérica
		cSeqProx := AllTrim(QRYSEQ->QU2_CHKLST)
		nSeqNum  := Val(SubStr(cSeqProx, nTamPref + 1)) + 1
	Else
		// Primeira sequência
		nSeqNum := 1
	EndIf

	QRYSEQ->(DbCloseArea())

	// Monta o código com zeros à esquerda (assumindo 3 dígitos)
	cSeqProx := StrZero(nSeqNum, 3)

	M->QU2_XSEQ   := cSeqProx
	M->QU2_CHKLST := AllTrim(cPrefix) + cSeqProx

Return cSeqProx
