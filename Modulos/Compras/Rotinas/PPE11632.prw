#include "protheus.ch"
#include "totvs.ch"
#include "TopConn.ch"

User Function PPE11632(cRotina, cDoc, cSerie, cForne, nLoja, cChaveNfe)
	Local lRet        := .T.
	Local cOrdPrd     := ""
	Local cNumNF      := ""
	Local cQuery      := ""
	Local cLoja       := nLoja
	Local cArmazem    := ""
	Local cTopMovi    := ""
	Local cSerieDoc   := ""
	Local cChave      := ""
	Local cFornecedor := ""
	Local cLojaForn   := ""
	Local aValidOrd   := {}
	Local cMsgLog     := ""

	cMsgLog += "=== INICIO PPE11632 - Rotina:" + cRotina + " ===" + CRLF
	cMsgLog += "[INFO] NF:" + cDoc + " Serie:" + cSerie + " Fornecedor:" + cForne + " Loja:" + cLoja + CRLF

	// --- Parâmetros SX6 ---
	If FWSX6Util():ExistsParam("HP_1163ARM") .AND. FWSX6Util():ExistsParam("HP_1163TM")
		cArmazem := GetMV("HP_1163ARM")
		cTopMovi := GetMV("HP_1163TM")
		cMsgLog  += "[OK] Parametros - ARM:" + cArmazem + " / TM:" + cTopMovi + CRLF
	Else
		cMsgLog += "[ERRO] Parametro HP_1163ARM ou HP_1163TM nao encontrado na SX6." + CRLF
		CONOUT(cMsgLog)
		Return .F.
	EndIf

	// --- Busca documento de entrada ---
	cQuery := "SELECT F1.F1_DOC      AS DOC,      " + CRLF
	cQuery += "       F1.F1_SERIE    AS SERIE,     " + CRLF
	cQuery += "       F1.F1_CHVNFE  AS CHAVE,     " + CRLF
	cQuery += "       F1.F1_FORNECE AS FORNECEDOR, " + CRLF
	cQuery += "       D1.D1_OP      AS OP,         " + CRLF
	cQuery += "       F1.F1_LOJA    AS LOJA        " + CRLF
	cQuery += "  FROM " + RetSqlName("SF1") + " F1 " + CRLF
	cQuery += " INNER JOIN " + RetSqlName("SD1") + " D1 " + CRLF
	cQuery += "    ON D1.D1_DOC    = F1.F1_DOC    " + CRLF
	cQuery += "   AND D1.D1_SERIE  = F1.F1_SERIE  " + CRLF
	cQuery += "   AND D1.D_E_L_E_T_ <> '*'        " + CRLF
	cQuery += " WHERE F1.D_E_L_E_T_ <> '*'        " + CRLF
	cQuery += "   AND F1.F1_STATUS  <> ' '         " + CRLF
	cQuery += "   AND D1.D1_OP      <> ' '         " + CRLF
	cQuery += "   AND F1.F1_DOC     = '" + cDoc    + "'" + CRLF
	cQuery += "   AND F1.F1_SERIE   = '" + cSerie  + "'" + CRLF
	cQuery += "   AND F1.F1_FORNECE = '" + cForne  + "'" + CRLF
	cQuery += "   AND F1.F1_LOJA    = '" + cLoja   + "'" + CRLF

	If (cRotina == "PMN02701" .OR. cRotina == 'MATA103FIM') .AND. (!Empty(cChaveNfe))
		cQuery += "   AND F1.F1_CHVNFE = '" + cChaveNfe + "'"
	EndIf

	TCQuery cQuery New Alias "QRY_D1"

	If QRY_D1->(!Eof())
		cOrdPrd     := AllTrim(QRY_D1->OP)
		cNumNF      := AllTrim(QRY_D1->DOC)
		cSerieDoc   := AllTrim(QRY_D1->SERIE)
		cChave      := AllTrim(QRY_D1->CHAVE)
		cFornecedor := AllTrim(QRY_D1->FORNECEDOR)
		cLojaForn   := AllTrim(QRY_D1->LOJA)

		cMsgLog += "[OK] Documento localizado - NF:" + cNumNF + " Serie:" + cSerieDoc + CRLF
		cMsgLog += "[OK] Fornecedor:" + cFornecedor + " Loja:" + cLojaForn + CRLF
		cMsgLog += "[INFO] D1_OP retornada (raw):[" + cOrdPrd + "] Tamanho:" + cValToChar(Len(cOrdPrd)) + CRLF
	Else
		lRet    := .F.
		cMsgLog += "[ERRO] Documento nao localizado - NF:" + cDoc + " Serie:" + cSerie + CRLF
		CONOUT(cMsgLog)
	EndIf

	QRY_D1->(DbCloseArea())

	// --- Só continua se achou o documento E a OP não está vazia ---
	If lRet .AND. !Empty(cOrdPrd)

		cMsgLog += "[INFO] Validando OP: [" + cOrdPrd + "]" + CRLF
		aValidOrd := fValidOp(cOrdPrd, @cMsgLog)  // passa cMsgLog por referência

		// Só grava na Z51 se a OP foi validada com sucesso
		If aValidOrd[1]
			cMsgLog += "[OK] OP validada - Produto:" + aValidOrd[3] + ;
				" Quantidade:" + cValToChar(aValidOrd[2]) + CRLF

			DbSelectArea("Z51")
			Z51->(DbSetOrder(1))

			If RecLock("Z51", .T.)
				Z51->Z51_FILIAL    := FWxFilial("Z51")
				Z51->Z51_OP        := cOrdPrd
				Z51->Z51_DOC       := cNumNF
				Z51->Z51_SERIE     := cSerieDoc
				Z51->Z51_COD       := aValidOrd[3]
				Z51->Z51_QUANT		 := aValidOrd[2]
				Z51->Z51_TM        := cTopMovi
				Z51->Z51_DTGRV     := Date()
				Z51->Z51_HRGRV     := Time()
				Z51->Z51_PROCES    := "N"
				Z51->Z51_MSGLOG    := cMsgLog
				Z51->(MsUnlock())

				cMsgLog += "[OK] Registro gravado na Z51 com sucesso." + CRLF
			Else
				cMsgLog += "[ERRO] Nao foi possivel obter lock na Z51." + CRLF
				lRet := .F.
			EndIf

			Z51->(DbCloseArea())
		Else
			// OP não atende critérios — NÃO grava nada, apenas loga
			cMsgLog += "[AVISO] OP [" + cOrdPrd + "] nao atende os criterios. Nenhum registro gravado na Z51." + CRLF
		EndIf

	ElseIf lRet .AND. Empty(cOrdPrd)
		// Documento encontrado mas sem OP — ignora silenciosamente
		cMsgLog += "[AVISO] D1_OP em branco. Nenhum processamento realizado." + CRLF
	EndIf

	CONOUT(cMsgLog)

Return lRet


// ------------------------------------------------------------

Static Function fValidOp(NumOp, cMsgLog)
	Local lExistOp  := .F.
	Local cAlias    := ""
	Local nQuant    := 0
	Local cProduto  := ""
	Local cQuerySC2 := ""

	// Desmembra a OP — ajuste os SubStr conforme o tamanho real do campo D1_OP
	Local cNum  := AllTrim(SubStr(NumOp, 1, 6))
	Local cItem := AllTrim(SubStr(NumOp, 7, 2))
	Local cSeq  := AllTrim(SubStr(NumOp, 9, 3))

	cMsgLog += "[DEBUG] fValidOp - Num:[" + cNum + "] Item:[" + cItem + "] Seq:[" + cSeq + "]" + CRLF

	cQuerySC2 := " SELECT COUNT(*)  AS TOTAL,  " + CRLF
	cQuerySC2 += "        C2_QUANT  AS C2_QUANT,   " + CRLF
	cQuerySC2 += "        C2_PRODUTO AS C2_PRODUTO  " + CRLF
	cQuerySC2 += " FROM " + RetSqlName("SC2") + " SC2 " + CRLF
	cQuerySC2 += " WHERE SC2.D_E_L_E_T_ <> '*'         " + CRLF
	cQuerySC2 += "   AND SC2.C2_FILIAL  = '" + FWxFilial("SC2") + "' " + CRLF  // <<< filial
	cQuerySC2 += "   AND SC2.C2_NUM     = '" + cNum    + "' " + CRLF
	cQuerySC2 += "   AND SC2.C2_ITEM    = '" + cItem   + "' " + CRLF
	cQuerySC2 += "   AND SC2.C2_SEQUEN  = '" + cSeq    + "' " + CRLF
	cQuerySC2 += "   AND SC2.C2_TPOP    = 'F'              " + CRLF
	cQuerySC2 += "   AND SC2.C2_XPLATAF = 'UT'             " + CRLF
	cQuerySC2 += " GROUP BY C2_PRODUTO, C2_QUANT           "

	cMsgLog += "[DEBUG] Query SC2:" + CRLF + cQuerySC2 + CRLF

	TCQUERY cQuerySC2 NEW ALIAS (cAlias := GetNextAlias())

	If (cAlias)->(!Eof()) .And. (cAlias)->TOTAL > 0
		lExistOp := .T.
		nQuant   := (cAlias)->C2_QUANT
		cProduto := AllTrim((cAlias)->C2_PRODUTO)
		cMsgLog  += "[OK] SC2 encontrada - Produto:" + cProduto + " Qtd:" + cValToChar(nQuant) + CRLF
	Else
		cMsgLog += "[AVISO] SC2 sem resultado para Num:" + cNum + " Item:" + cItem + " Seq:" + cSeq + CRLF
	EndIf

	(cAlias)->(DbCloseArea())

Return {lExistOp, nQuant, cProduto}
