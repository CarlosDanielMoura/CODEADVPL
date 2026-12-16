#Include "Protheus.ch"
#Include "TOTVS.ch"
#Include "TopConn.ch"

/*/{Protheus.doc} PPE10051
PE que e disparado a partir do MT100TOK para validacao geração das dispesa de importação no documento de entrada.
@type     function
@author   Carlos Daniel  
@since    14/01/2026
/*/
User Function PPE10051(nOpcao)
	Local lRet   := .T.
	Local cNota  := SD1->D1_DOC
	Local cSerie := SD1->D1_SERIE
	Local cAlias := ""
	Local cQuery := ""

	If (nOpcao == 3)
		cQuery := " SELECT " + CRLF
		cQuery += "     DKD.DKD_XCONTC AS NUMERO_PROCESSO, " + CRLF
		cQuery += "     D1.D1_DOC AS NOTA_FISCAL, " + CRLF
		cQuery += "     D1.D1_SERIE AS SERIE, " + CRLF
		cQuery += "     D1.D1_FORNECE AS FORNECEDOR, " + CRLF
		cQuery += "     D1.D1_LOJA AS LOJA, " + CRLF
		cQuery += "     SUM(D1.D1_CUSTO) AS VLR_TOTAL, " + CRLF
		cQuery += "     COUNT(D1.D1_ITEM) AS QTD_ITENS, " + CRLF
		cQuery += "     LISTAGG(D1.D1_ITEM, ', ') WITHIN GROUP (ORDER BY D1.D1_ITEM) AS ITENS_AGRUPADOS " + CRLF
		cQuery += " FROM " + RetSqlName("SD1") + " D1 " + CRLF
		cQuery += " INNER JOIN " + RetSqlName("SB1") + " B1 " + CRLF
		cQuery += "     ON D1.D1_COD = B1.B1_COD " + CRLF
		cQuery += "     AND B1.B1_FILIAL = '" + FWxFilial("SB1") + "' " + CRLF
		cQuery += "     AND B1.D_E_L_E_T_ <> '*' " + CRLF
		cQuery += " LEFT JOIN " + RetSqlName("DKD") + " DKD " + CRLF
		cQuery += "     ON DKD.DKD_DOC = D1.D1_DOC " + CRLF
		cQuery += "     AND DKD.DKD_ITEM = D1.D1_ITEM " + CRLF
		cQuery += "     AND DKD.D_E_L_E_T_ <> '*' " + CRLF
		cQuery += "     AND DKD.DKD_FILIAL = '" + FWxFilial("DKD") + "' " + CRLF
		cQuery += " WHERE D1.D1_DOC = '" + cNota + "'" + CRLF
		cQuery += "     AND D1.D1_SERIE = '" + cSerie + "'" + CRLF
		cQuery += "     AND D1.D_E_L_E_T_ <> '*' " + CRLF
		cQuery += "     AND B1.B1_XDESIMP = 'S'" + CRLF
		cQuery += "     AND D1.D1_FILIAL = '" + FWxFilial("SD1") + "' " + CRLF
		cQuery += " GROUP BY DKD.DKD_XCONTC, D1.D1_DOC, D1.D1_SERIE, D1.D1_FORNECE, D1.D1_LOJA " + CRLF
		cQuery += " ORDER BY DKD.DKD_XCONTC " + CRLF

		TCQUERY cQuery NEW ALIAS (cAlias := GetNextalias())

		While !(cAlias)->(Eof())
			If ExistBlock("CriaProcces")
				u_CriaProcces((cAlias)->NOTA_FISCAL, (cAlias)->SERIE, (cAlias)->VLR_TOTAL, ;
					(cAlias)->FORNECEDOR, (cAlias)->LOJA, (cAlias)->NUMERO_PROCESSO)
			EndIf

			(cAlias)->(DbSkip())
		EndDo

		(cAlias)->(DbCloseArea())
	EndIf

Return lRet


/*/{Protheus.doc} CriaProcces
Função que irá inserir na tabela Z46
/*/
User Function CriaProcces(cNF, cSerie, nVlrTotal, cForne, cLoja, cNumPro)
	Local lRet      := .T.
	Local cSerieNew := "R1"

	cSerieNew := ProxSerie(cNF, cForne, cLoja)

	Begin Transaction
		RecLock("Z46", .T.)
		Z46->Z46_FILIAL := FWxFilial("Z46")
		Z46->Z46_CODIGO := GetSXENum("Z46", "Z46_CODIGO")
		Z46->Z46_DOCUME := cNF
		Z46->Z46_SERIE  := cSerieNew
		Z46->Z46_NPROCE := cNumPro
		Z46->Z46_FIL    := FWxFilial("Z46")
		Z46->Z46_FORNEC := cForne
		Z46->Z46_LOJA   := cLoja
		Z46->Z46_VALOR  := nVlrTotal
		Z46->Z46_FLAGPR := "N"
		Z46->Z46_DTREGI := Date()
		Z46->(MsUnlock())
		ConfirmSX8()
	End Transaction

Return lRet


/*/{Protheus.doc} ProxSerie
Retorna a próxima série disponível (R1, R2, R3...)
@param cNF    - Número da nota
@param cForne - Código do fornecedor
@param cLoja  - Loja do fornecedor
@return cSerie - Próxima série disponível
/*/
Static Function ProxSerie(cNF, cForne, cLoja)
	Local cAlias  := GetNextAlias()
	Local cSerie  := "R1"
	Local cQuery  := ""
	Local nUltNum := 0

	cQuery := " SELECT MAX(Z46_SERIE) AS ULTIMA_SERIE " + CRLF
	cQuery += " FROM " + RetSqlName("Z46") + CRLF
	cQuery += " WHERE Z46_FILIAL = '" + FWxFilial("Z46") + "'" + CRLF
	cQuery += "   AND Z46_DOCUME = '" + cNF + "'" + CRLF
	cQuery += "   AND Z46_FORNEC = '" + cForne + "'" + CRLF
	cQuery += "   AND Z46_LOJA = '" + cLoja + "'" + CRLF
	cQuery += "   AND Z46_SERIE LIKE 'R%'" + CRLF
	cQuery += "   AND D_E_L_E_T_ <> '*'" + CRLF

	TCQUERY cQuery NEW ALIAS (cAlias)

	If !(cAlias)->(Eof()) .And. !Empty((cAlias)->ULTIMA_SERIE)
		nUltNum := Val(SubStr((cAlias)->ULTIMA_SERIE, 2))
		nUltNum++
		cSerie := "R" + cValToChar(nUltNum)
	EndIf

	(cAlias)->(DbCloseArea())

Return cSerie
