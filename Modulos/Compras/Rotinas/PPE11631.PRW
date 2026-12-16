#include "protheus.ch"
#include "totvs.ch"
#include "TopConn.ch"

/*/{Protheus.doc} PPE11631
Ponto de entrada vai ser executado após a inclusão do documento de entrada, para realizar o processamento necessário para o módulo de compras.
@type user function
@author Carlos Daniel
@since 18/02/2026
@version 1.0.0
@see https://centraldeatendimento.totvs.com/hc/pt-br/articles/360051014554-Cross-Segmento-TOTVS-Backoffice-Linha-Protheus-ADVPL-Produ%C3%A7%C3%A3o-Simples-Estorno-com-ExecAuto-MATA250
/*/

//TODO - Criar parametro para Tipo de Movimentação, Armazem;
User Function PPE11631(nOp)
	Local lRet 			:= .T.
	Local nPos 			:= 0
	Local aValidOrd := {}
	Local cArmazem 	:= ""
	Local cTopMovi  := ""
	Local nPosPrd 	:= 0
	Local cOrdPrd   :=  ""
	Local nPosNF 		:= 0
	Local cNumNF 		:= ""


	If nOp == 4

		If FWSX6Util():ExistsParam("HP_1163ARM") .AND. FWSX6Util():ExistsParam("HP_1163TM")
			cArmazem := GetMV("HP_1163ARM")
			cTopMovi := GetMV("HP_1163TM")
			nPos := aScan(ACOLS, {|x| AllTrim(Upper(x[32])) $ cArmazem})

			nPosPrd := aScan(aHeader, {|x| AllTrim(x[2]) == "D1_OP"})
			cOrdPrd := aCols[1][nPosPrd]

			CONOUT("Ordem de Produção encontrada: " + cOrdPrd + " para o documento: " + cNumNF)
			
			nPosNF := aScan(aHeader, {|x| AllTrim(x[2]) == "D1_DOC"})
			cNumNF := aCols[1][nPosNF]
			aValidOrd := fValidOp(cOrdPrd)
			If nPos > 0 .AND. !Empty(cOrdPrd) .AND. aValidOrd[1]
				fApontOrd(cTopMovi, aValidOrd[3], aValidOrd[2], cOrdPrd, cNumNF)
			Else
				lRet := .T.
			EndIf
		Else
			CONOUT("Parâmetro HP_1163ARM ou HP_1163TM não encontrado. Verifique a tabela SX6.")
		EndIf



	EndIf
Return lRet

/*/{Protheus.doc}  fValidOp
	Verifica se a Ordem de Produção está como firme e retorna itens em array.
/*/
Static Function  fValidOp(NumOp)
	Local lExistOp 	:= .F.
	Local cAlias 		:= ""
	Local cNum 			:= ""
	Local cItem 		:= ""
	Local cSeq 			:= ""
	Local cQuerySC2 := ''

	// Desmembra a OP
	cNum 	:= SubStr(NumOp, 1, 6)
	cItem := SubStr(NumOp, 7, 2)
	cSeq 	:= SubStr(NumOp, 9, 3)

	cQuerySC2 := " SELECT COUNT(*) AS TOTAL, " + CRLF
	cQuerySC2 += "  C2_QUANT, " + CRLF
	cQuerySC2 += "  C2_PRODUTO  " + CRLF
	cQuerySC2 += " FROM " + RetSqlName("SC2") + " SC2 " + CRLF
	cQuerySC2 += " WHERE SC2.D_E_L_E_T_ <> '*' " + CRLF
	cQuerySC2 += "   AND SC2.C2_NUM = '" + cNum + "' " + CRLF
	cQuerySC2 += "   AND SC2.C2_ITEM = '" + cItem + "' " + CRLF
	cQuerySC2 += "   AND SC2.C2_SEQUEN = '" + cSeq + "' " + CRLF
	cQuerySC2 += "   AND SC2.C2_TPOP = 'F' " + CRLF
	cQuerySC2 += "   AND SC2.C2_XPLATAF = 'UT' " + CRLF
	cQuerySC2 += " GROUP BY C2_PRODUTO, C2_QUANT, C2_CC "

	TCQUERY cQuerySC2 NEW ALIAS (cAlias := GetNextAlias())

	If (cAlias)->(!Eof()) .And. (cAlias)->TOTAL > 0
		lExistOp := .T.
		nQuant := (cAlias)->C2_QUANT
		cProduto := (cAlias)->C2_PRODUTO
	Else
		lExistOp := .F.
		nQuant := 0
		cProduto := ""
	EndIf

	(cAlias)->(DbCloseArea())
Return {lExistOp , nQuant, cProduto}

/*/{Protheus.doc} fApontOrd
	Funcao que irá fazer o apontamento automatico na rotina de produção simples.
/*/
Static Function fApontOrd(cTM, cCod, cQuant,cOp, cDoc)
	Local aVetor 				:= {}
	Local nOpc   				:= 3
	Local cMsg   				:= ""
	local nAux 	 				:= 0
	Local aLogAuto      := {}
	Local lAprov				:= .F.

	Private lMsErroAuto     := .F.
	Private lMSHelpAuto     := .T.
	Private lAutoErrNoFile  := .T.

	aVetor := { {"D3_OP" ,cOp ,NIL},;
		{"D3_COD" ,cCod ,NIL},;
		{"D3_QUANT" ,cQuant ,NIL},; // {"D3_PARCTOT" , "P" ,NIL},;
		{"D3_TM" ,cTM ,NIL}}

	MSExecAuto({|x, y| mata250(x, y)},aVetor, nOpc )

	If lMsErroAuto
		aLogAuto := GetAutoGRLog()
		For nAux := 1 To Len(aLogAuto)
			cMsg += aLogAuto[nAux]
		Next
		lAprov := .F.
		fExecEnd(cOp,cCod,cDoc,lAprov, cMsg)
		CONOUT("Erro ao incluir apontamento simples para OP: " + cValToChar(cOp) + " e Doc: " + cValToChar(cDoc) + " e quantidade de: " + cValToChar(cQuant))
	else
		CONOUT("Apontamento simples incluido com sucesso")
		cMsg := "Apontamento simples incluido com sucesso para OP: " + cValToChar(AllTrim(cOp)) + " e Doc: " + cValToChar(cDoc) + " e quantidade de: " + cValToChar(cQuant)
		lAprov := .T.
		fExecEnd(cOp,cCod,cDoc,lAprov, cMsg)
	Endif
Return


/*/{Protheus.doc} fExecEnd
	Função que vai inserir dados na rotina PMN11631, para fins de monitoramento
/*/
Static Function fExecEnd(cOP,cProd,cDoc,lAprov, cMsg)
	DBSelectArea("Z48")
	If RecLock('Z48',.T.)
		Z48->Z48_FILIAL 	:= FWxFilial('Z48')
		Z48->Z48_COD    	:= GetSxeNum("Z48","Z48_COD")
		Z48->Z48_OP 			:= cOP
		Z48->Z48_PROD 		:= cProd
		Z48->Z48_DOC 			:= cDoc
		Z48->Z48_DTEXEC 	:= Date()
		Z48->Z48_HR		  	:= Left(Time(),5)
		Z48->Z48_STATUS 	:= IIf(lAprov, "P", "N")
		If (lAprov)
			Z48->Z48_SUCESS := cMsg
		Else
			Z48->Z48_REJEIT := cMsg
		EndIf
		Z48->(MsUnlock())
	EndIf
	Z48->(DbCloseArea())
Return

