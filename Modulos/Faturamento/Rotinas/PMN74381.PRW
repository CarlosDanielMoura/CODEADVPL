#include "totvs.ch"
#include "topconn.ch"
#include "protheus.ch"

/*/{Protheus.doc} PMN74381
Tela de entrada para processar retorno de racks.
@type user function
@author Carlos Daniel 
@since 25/08/2026
@version 1.0.0
/*/
User Function PMN74381(param_name)

	Local oDlg
	Local cProduto     := Space(15)
	Local nQtd         := 0
	Local cFornecedor  := Space(15)
	Local cCC          := Space(09)
	Local nFrete       := 0
	Local nPesoLiq     := 0
	Local cLoja        := Space(02)
	Local nTxConversao := 0
	Local cTpOper			:= Space(06)
	Local cCtr 				:= Space(60)

	DEFINE MSDIALOG oDlg TITLE "Processar Retorno de Racks" FROM 0,0 TO 350,800 PIXEL

	// ---------- Linha 1 ----------
	@ 015, 010 SAY "Produto:"      SIZE 050,010 OF oDlg PIXEL
	@ 013, 065 MSGET cProduto      SIZE 080,010 OF oDlg PIXEL F3 'SB1'

	@ 015, 220 SAY "Fornecedor:"   SIZE 050,010 OF oDlg PIXEL
	@ 013, 275 MSGET cFornecedor   SIZE 080,010 OF oDlg PIXEL F3 'SA2'

	// ---------- Linha 2 ----------
	@ 040, 010 SAY "Loja:"         SIZE 050,010 OF oDlg PIXEL
	@ 038, 065 MSGET cLoja         SIZE 035,010 OF oDlg PIXEL

	@ 040, 220 SAY "Tp. Oper:"     SIZE 050,010 OF oDlg PIXEL
	@ 038, 275 MSGET cTpOper       SIZE 080,010 OF oDlg PIXEL F3 'DJ'

	// ---------- Linha 3 ----------
	@ 065, 010 SAY "C.C:"          SIZE 050,010 OF oDlg PIXEL
	@ 063, 065 MSGET cCC           SIZE 080,010 OF oDlg PIXEL F3 'CTT'

	@ 065, 220 SAY "Frete:"        SIZE 050,010 OF oDlg PIXEL
	@ 063, 275 MSGET nFrete        SIZE 080,010 OF oDlg PIXEL PICTURE "@E 999,999.99"

	// ---------- Linha 4 ----------
	@ 090, 010 SAY "Peso Liquido:" SIZE 050,010 OF oDlg PIXEL
	@ 088, 065 MSGET nPesoLiq      SIZE 080,010 OF oDlg PIXEL PICTURE "@E 999,999.99"

	@ 090, 220 SAY "Qtd:"          SIZE 050,010 OF oDlg PIXEL
	@ 088, 275 MSGET nQtd          SIZE 080,010 OF oDlg PIXEL PICTURE "@E 999,999"

	// ---------- Linha 5 ----------
	@ 115, 010 SAY "Tx. Conv:"     SIZE 050,010 OF oDlg PIXEL
	@ 113, 065 MSGET nTxConversao  SIZE 080,010 OF oDlg PIXEL PICTURE "@E 999,999.9999"

	@ 113, 220 SAY "Nº Contrato:"  SIZE 050,010 OF oDlg PIXEL
	@ 113, 275 MSGET cCtr          SIZE 080,010 OF oDlg PIXEL



	// ---------- Botões ----------
	@ 150, 220 BUTTON "Cancelar" SIZE 040, 013 PIXEL OF oDlg ;
		ACTION (oDlg:End())

	@ 150, 275 BUTTON "Processar" SIZE 040, 013 PIXEL OF oDlg ;
		ACTION (FwMsgRun( ,{|| Processa7438(@cProduto, @nQtd, @cFornecedor, @cLoja, @cTpOper, @cCC, @nFrete, @nPesoLiq, @nTxConversao, @cCtr, oDlg)  }, "Processando", "Aguarde...Gerando pedido de Venda" ) )

	ACTIVATE MSDIALOG oDlg CENTERED

Return


/*/{Protheus.doc} Processa7438
Rotina de processamento do retorno de racks.
@type static function
@author Carlos Daniel
@since 25/08/2026
@version 1.0.0
/*/
Static Function Processa7438(cProd, nQtd, cForn, cLoja, cTpOper, cCC, nFrete, nPesoLiq, nTxConv, cCtr, oDlg)

	If Empty(cProd)
		MsgAlert("Informe o produto!", "Atenção")
		Return
	EndIf

	If nQtd <= 0
		MsgAlert("Informe uma quantidade válida!", "Atenção")
		Return
	EndIf

	if Empty(cForn)
		MsgAlert("Informe o fornecedor!", "Atenção")
		Return
	EndIf

	if Empty(cCC)
		MsgAlert("Informe o centro de custo!", "Atenção")
		Return
	EndIf

	if Empty(cLoja)
		MsgAlert("Informe a loja!", "Atenção")
		Return
	EndIf

	if nFrete < 0
		MsgAlert("Informe um valor de frete válido!", "Atenção")
		Return
	EndIf

	if nPesoLiq < 0
		MsgAlert("Informe um valor de peso líquido válido!", "Atenção")
		Return
	EndIf

	If ( ExistBlock("PMN74382") )
		U_PMN74382(cProd, nQtd, cForn, cLoja,cTpOper, cCC, nFrete, nPesoLiq, nTxConv, cCtr)
	EndIf

	cProd		     := Space(15)
	nQtd         := 0
	cForn  			 := Space(15)
	cCC          := Space(09)
	nFrete       := 0
	nPesoLiq     := 0
	cLoja        := Space(02)
	nTxConversao := 0
	cTpOper			 := Space(06)
	cCtr 				 := Space(60)
Return
