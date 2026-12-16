#Include "topconn.ch"
#Include "protheus.ch"

User Function PMN74382(cProd, nQtd, cFornecedor, cLoja, cTpOper, cCC, nFrete, nPesoLiq, nTxConv, cCtr)
	Local aCabec         := {}
	Local aItens         := {}
	Local aLinha         := {}
	Local aItensAlocados := {}
	Local cDoc           := ""
	Local cQuery         := ""
	Local cItem          := ""
	Local cIdentB6       := ""
	Local nQtdRestante   := nQtd
	Local nQtdPegar      := 0
	Local nX             := 0
	Local cMsg           := ""
	Local nTotalVol      := 0

	Private lMsErroAuto    := .F.
	Private lAutoErrNoFile := .F.

	ConOut("Teste de Inclusao")
	ConOut("Inicio: " + Time())

	// ===================== MONTAGEM DA QUERY =====================
	cQuery := " SELECT B6.B6_PRODUTO, "
	cQuery += "        B6.B6_CLIFOR, "
	cQuery += "        B6.B6_LOJA, "
	cQuery += "        B6.B6_DOC, "
	cQuery += "        B6.B6_SERIE, "
	cQuery += "        B6.B6_PRUNIT, "
	cQuery += "        B6.B6_IDENT, "
	cQuery += "        B6.B6_SALDO, "
	cQuery += "        B6.B6_QULIB, "
	cQuery += "        B6.B6_EMISSAO, "
	cQuery += "        B6.B6_LOCAL, "
	cQuery += "        B6.R_E_C_N_O_ AS RECNOB6 "
	cQuery += "   FROM " + RetSqlName("SB6") + " B6 "
	cQuery += "  WHERE B6.D_E_L_E_T_ <> '*' "
	cQuery += "    AND B6.B6_SALDO   > 0 "
	cQuery += "    AND B6.B6_QULIB   = 0 "
	cQuery += "    AND B6.B6_PODER3  = 'R' "
	cQuery += "    AND B6.B6_FILIAL  = '" + xFilial("SB6") + "' "
	cQuery += "    AND B6.B6_PRODUTO = '" + cProd + "' "
	cQuery += "    AND B6.B6_ATEND  <> 'S' "
	cQuery += "    AND B6.B6_LOJA    = '01' "
	cQuery += "    AND EXISTS ( SELECT 1 "
	cQuery += "                   FROM " + RetSqlName("SD1") + " D1 "
	cQuery += "                  WHERE D1.D_E_L_E_T_ <> '*' "
	cQuery += "                    AND D1.D1_DOC   = B6.B6_DOC "
	cQuery += "                    AND D1.D1_SERIE = B6.B6_SERIE ) "
	cQuery += "    AND NOT EXISTS ( SELECT 1 "
	cQuery += "                       FROM " + RetSqlName("SC6") + " C6 "
	cQuery += "                      WHERE C6.D_E_L_E_T_ <> '*' "
	cQuery += "                        AND C6.C6_NFORI    = B6.B6_DOC "
	cQuery += "                        AND C6.C6_SERIORI  = B6.B6_SERIE "
	cQuery += "                        AND C6.C6_IDENTB6  = B6.B6_IDENT ) "
	cQuery += "ORDER BY B6.B6_EMISSAO ASC, B6.B6_DTDIGIT ASC, B6.R_E_C_N_O_ ASC "


	cQuery := ChangeQuery(cQuery)

	If Select("TMPB6") > 0
		TMPB6->(DbCloseArea())
	EndIf

	TCQUERY cQuery NEW ALIAS "TMPB6"

	TMPB6->(DbGoTop())

	cQuery := ChangeQuery(cQuery)

	If Select("TMPB6") > 0
		TMPB6->(DbCloseArea())
	EndIf

	TCQUERY cQuery NEW ALIAS "TMPB6"

	TMPB6->(DbGoTop())

	If TMPB6->(Eof())
		TMPB6->(DbCloseArea())
		MsgAlert("Nao foi encontrado saldo disponivel para o Produto/Fornecedor/Loja informados.", "Atencao")
		ConOut("Query sem retorno para Produto: " + cProd + " Fornecedor: " + cFornecedor + " Loja: " + cLoja)
		Return ""
	EndIf

	DbSelectArea("SD1")
	SD1->(DbSetOrder(1))  // D1_FILIAL+D1_DOC+D1_SERIE+D1_FORNECE+D1_LOJA+D1_COD+D1_ITEM

	// ===================== LOGICA FIFO =====================
	While !TMPB6->(Eof()) .And. nQtdRestante > 0

		If TMPB6->B6_SALDO <= nQtdRestante
			nQtdPegar := TMPB6->B6_SALDO
		Else
			nQtdPegar := nQtdRestante
		EndIf

		nTotalVol += nQtdPegar

		cItem    := ""
		cIdentB6 := ""

		If SD1->(MsSeek(FWxFilial('SD1') + TMPB6->B6_DOC + TMPB6->B6_SERIE))

			While !SD1->(Eof()) .And. ;
					SD1->D1_FILIAL == FWxFilial('SD1') .And. ;
					SD1->D1_DOC    == TMPB6->B6_DOC .And. ;
					SD1->D1_SERIE  == TMPB6->B6_SERIE

				If AllTrim(SD1->D1_IDENTB6) == AllTrim(TMPB6->B6_IDENT) .And. ;
						AllTrim(SD1->D1_COD) == AllTrim(cProd)

					cItem    := SD1->D1_ITEM
					cIdentB6 := SD1->D1_IDENTB6
					Exit

				EndIf

				SD1->(DbSkip())
			EndDo

		EndIf

		aAdd(aItensAlocados, {;
			TMPB6->B6_PRODUTO,;  //[1]
		TMPB6->B6_CLIFOR,;   //[2]
		TMPB6->B6_LOJA,;     //[3]
		TMPB6->B6_DOC,;      //[4]
		TMPB6->B6_SERIE,;    //[5]
		TMPB6->B6_PRUNIT,;   //[6]
		nQtdPegar,;          //[7]
		TMPB6->B6_EMISSAO,;  //[8]
		cItem,;              //[9]
		cIdentB6,;					//[10]
		TMPB6->B6_LOCAL})   //[11]
		nQtdRestante -= nQtdPegar

		TMPB6->(DbSkip())
	EndDo

	SD1->(DbCloseArea())
	TMPB6->(DbCloseArea())

	If nQtdRestante > 0
		ConOut("Saldo insuficiente! Faltaram " + AllTrim(Str(nQtdRestante)) + " unidades.")
		If !MsgYesNo("Atencao: saldo disponivel insuficiente para atender a quantidade total." + CRLF + ;
				"Quantidade solicitada: " + AllTrim(Str(nQtd)) + CRLF + ;
				"Quantidade alocada: "    + AllTrim(Str(nQtd - nQtdRestante)) + CRLF + ;
				"Quantidade faltante: "   + AllTrim(Str(nQtdRestante)) + CRLF + CRLF + ;
				"Deseja gerar o pedido apenas com a quantidade disponivel?", "Saldo Parcial")

			ConOut("Operacao cancelada pelo usuario devido a saldo insuficiente.")
			Return ""

		EndIf

	EndIf


	// Se nao alocou nada, nao ha o que gerar
	If Len(aItensAlocados) == 0
		MsgAlert("Nao ha itens alocados para gerar o pedido.", "Atencao")
		Return ""
	EndIf

	// ===================== MONTAGEM DO CABECALHO =====================
	cDoc := GetSxeNum("SC5", "C5_NUM")
	RollBAckSx8()

	aadd(aCabec, {"C5_NUM"      , cDoc          				, Nil})
	aadd(aCabec, {"C5_TIPO"     , "B"           				, Nil})
	aadd(aCabec, {"C5_CLIENTE"  , cFornecedor   				, Nil})
	aadd(aCabec, {"C5_LOJACLI"  , cLoja         				, Nil})
	aadd(aCabec, {"C5_TRANSP"   , '00063'       				, Nil})
	aadd(aCabec, {"C5_TIPOCLI"  , 'X'           				, Nil})
	aadd(aCabec, {"C5_CONDPAG"  , 'SVC'         				, Nil})
	aadd(aCabec, {"C5_TPFRETE"  , 'C'           				, Nil})
	aadd(aCabec, {"C5_FRETE"    , nFrete        				, Nil})
	aadd(aCabec, {"C5_FRTCFOP"  , '7930'        				, Nil})
	aadd(aCabec, {"C5_PESOL"    , nPesoLiq      				, Nil})
	aadd(aCabec, {"C5_PBRUTO"   , nPesoLiq      				, Nil})
	aadd(aCabec, {"C5_VOLUME1"  , nTotalVol             , Nil})
	aadd(aCabec, {"C5_ESPECI1"  , 'Volume'     					, Nil})
	aadd(aCabec, {"C5_NUMER1"  	, cCtr   								, Nil})
	aadd(aCabec, {"C5_XINCO"    , 'CFR'        					, Nil})
	aadd(aCabec, {"C5_XMOECMX"  , 2            					, Nil})
	aadd(aCabec, {"C5_XTXCMX"   , nTxConv      					, Nil})

	CONOUT("Passou pelo Array do Cabecalho")

	// ===================== MONTAGEM DOS ITENS =====================
	For nX := 1 To Len(aItensAlocados)

		aLinha := {}
		aadd(aLinha,{"C6_ITEM"      , StrZero(nX,2)                , Nil})
		aadd(aLinha,{"C6_PRODUTO"   , aItensAlocados[nX][1]        , Nil})
		aadd(aLinha,{"C6_QTDVEN"    , aItensAlocados[nX][7]        , Nil})
		aadd(aLinha,{"C6_PRUNIT"    , aItensAlocados[nX][6]        , Nil})
		aadd(aLinha,{"C6_OPER"      , cTpOper                      , Nil})
		aadd(aLinha,{"C6_LOCAL"     , aItensAlocados[nX][11]       , Nil})
		aadd(aLinha,{"C6_NFORI"     , aItensAlocados[nX][4]        , Nil})
		aadd(aLinha,{"C6_SERIORI"   , aItensAlocados[nX][5]        , Nil})
		aadd(aLinha,{"C6_ITEMORI"   , aItensAlocados[nX][9]        , Nil})
		aadd(aLinha,{"C6_CC"        , cCC                          , Nil})
		aadd(aLinha,{"C6_IDENTB6"   , aItensAlocados[nX][10]       , Nil})
		aadd(aItens, aLinha)

	Next nX

	CONOUT("Passou pelo Array dos itens")
	CONOUT("Iniciando a gravacao")
	MSExecAuto({|a, b, c, d| MATA410(a, b, c, d)}, aCabec, aItens, 3, .F.)

	If !lMsErroAuto
		ConOut("Incluido com sucesso! Pedido " + cDoc)
		cMsg := "Pedido de Venda " + cDoc + " gerado com sucesso!"
		MsgInfo(cMsg, "Sucesso")
	Else
		ConOut("Erro na inclusao!")
		MOSTRAERRO()
	EndIf

Return cDoc
