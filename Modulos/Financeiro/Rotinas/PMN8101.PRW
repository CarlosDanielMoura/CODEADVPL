#include "totvs.ch"
#include "protheus.ch"
#include "topconn.ch"
#include "FwMvcDef.ch"


/*/{Protheus.doc} PMN8101
(long_description)
@type user function
@author Carlos Daniel
@since 17/04/2025
@version 1.0.0
/*/
User Function PMN8101
	Local aArea   		:= GetArea()
	Private oBrowse 	:= FWmBrowse():New()
	Private aRotina 	:= MenuDef()

	oBrowse:AddLegend("Z22_XSTATU == 'P'", "YELLOW", "Pendente Aprovação")
	oBrowse:AddLegend("Z22_XSTATU == 'A'", "GREEN", "Aprovado")
	oBrowse:AddLegend("Z22_XSTATU == 'R'", "RED", "Reprovado")
	oBrowse:AddLegend("Z22_XSTATU == 'C'", "GRAY", "Cancelado")
	oBrowse:AddLegend("Z22_XSTATU == 'F'", "BLUE", "Finalizado.")
	oBrowse:SetAlias( 'Z22' )
	oBrowse:SetDescription('Solicitação de Nota de DN/ND/NC')
	oBrowse:Activate()

	RestArea(aArea)
Return

/*
    Definição do Menu - Itens de menu
*/
Static Function MenuDef()

	Local aRotina := {}
	ADD OPTION aRotina Title 'Pesquisar' 					Action 'VIEWDEF.PMN8101' 					OPERATION 1 ACCESS 0
	ADD OPTION aRotina Title 'Visualizar' 				Action 'VIEWDEF.PMN8101' 					OPERATION 2 ACCESS 0
	ADD OPTION aRotina Title 'Incluir'    				Action 'VIEWDEF.PMN8101' 					OPERATION 3 ACCESS 0
	ADD OPTION aRotina Title 'Alterar'    				Action 'VIEWDEF.PMN8101' 					OPERATION 4 ACCESS 0
	ADD OPTION aRotina Title 'Excluir'    				Action 'VIEWDEF.PMN8101' 					OPERATION 5 ACCESS 0
	ADD OPTION aRotina Title 'Imprimir'   				Action 'VIEWDEF.PMN8101' 					OPERATION 8 ACCESS 0
	ADD OPTION aRotina Title 'Cancelar Nota'     	Action 'U_PMN810C()' 		 					OPERATION 9 ACCESS 0
	ADD OPTION aRotina Title 'Gerar PDF'       		Action 'U_GerarPDF()' 		 				OPERATION 9 ACCESS 0
Return aRotina

/*
    Definição do Model - Regras de negócio e dados
*/
Static Function ModelDef()
	Local oModel 					:= Nil
	Local oStPai 					:= FWFormStruct(1, 'Z22')
	Local fCommit 			:= {|| fCommit()}

	oModel	:= MPFormModel():New('PMN810M', ,,fCommit )

	oModel:AddFields('Z22MASTER',,oStPai)

	oStPai:SetProperty("Z22_XVLR"		, 		MODEL_FIELD_VALID	, 	{|| gatilhoVLR()}	)
	oStPai:SetProperty("Z22_XTP"		, 		MODEL_FIELD_VALID	, 	{|| myValid()}		)
	oStPai:SetProperty("Z22_XCODSW"	, 		MODEL_FIELD_WHEN	, 	{|| lWhenPais()}	)
	oStPai:SetProperty('Z22_XTPLAN'	,   	MODEL_FIELD_VALID,   FwBuildFeature(STRUCT_FEATURE_VALID,   'ExistCpo("SED", 	M->Z22_XTPLAN)')	)
	oStPai:SetProperty('Z22_XDEPA'	,   	MODEL_FIELD_VALID,   FwBuildFeature(STRUCT_FEATURE_VALID,   'ExistCpo("CTT", 	M->Z22_XDEPA)' )	)
	oStPai:SetProperty('Z22_XTEXTO'	,   	MODEL_FIELD_VALID,   FwBuildFeature(STRUCT_FEATURE_VALID,   'ExistCpo("SM4",	M->Z22_XTEXTO)')	)
	oStPai:SetProperty('Z22_XCODSW'	,   	MODEL_FIELD_VALID,   FwBuildFeature(STRUCT_FEATURE_VALID,   'ExistCpo("SM4", 	M->Z22_XCODSW)')	)
	oStPai:SetProperty('Z22_XTP'		,   	MODEL_FIELD_VALID,   FwBuildFeature(STRUCT_FEATURE_VALID,   'U_myValid()'										 )	)

	oModel:SetPrimaryKey({})
	oModel:SetVldActivate({|oModel| fPreVld(oModel)})
	oModel:SetDescription("Solicitação de Nota de DN/ND/NC")
	oModel:GetModel( 'Z22MASTER' ):SetDescription( 'Dados Principais para gerar Solicitação' )

Return oModel

/*
    Definição da View - Interface visual
*/
Static Function ViewDef()
	Local oModel
	Local oStrZ22
	Local oView

	oStrZ22   	:= FwFormStruct(2, 'Z22')

	oModel			:= FWLoadModel('PMN8101')

	oView       := FWFormView():New()
	oView:SetModel(oModel)
	oView:AddField('Z22MASTER', 	oStrZ22, 	'Z22MASTER'	)
	oView:CreateHorizontalBox( 'CABEC', 100 )
	oView:SetOwnerView( 'Z22MASTER'	, 'CABEC' 	)
	oView:EnableTitleView('Z22MASTER','Solicitação de Nota de DN/ND/NC')
Return oView

Static Function lWhenPais()
	Local oModel := FwModelActive()
	Local lWhen 		:= .T.
	Local cCodPAIS 	:= oModel:GetValue("Z22MASTER","Z22_XPAIS")

	Do Case
	Case cCodPAIS == "105"
		Return !lWhen
	End Case

Return lWhen

User Function myValid()
	Local oModel := FWModelActive()
	Local cTipoSolicit 	:= oModel:GetValue("Z22MASTER","Z22_XTP")
	If cTipoSolicit == "DN"
		oModel:SetValue("Z22MASTER","Z22_XGERA","S")
	EndIf
Return .T.




Static Function gatilhoVLR()
	Local oModel    := FWModelActive()
	Local nVlr      := oModel:GetValue("Z22MASTER", "Z22_XVLR")
	Local cTexto    := oModel:GetValue("Z22MASTER", "Z22_XMETXT")
	Local cMoeda    := oModel:GetValue("Z22MASTER", "Z22_XMOEDA")
	Local cValor    := ""
	Local cExtenso  := ""
	Local cVlrCont  := " "
	If !Empty(cTexto)
		If "%%VALOR%%" $ cTexto

			cValor    := Str(nVlr, 12, 2)
			cValor    := AllTrim(cValor)
			cValor    := StrTran(cValor, ",", ".")


			IF(AllTrim(cMoeda) == '1')
				cExtenso  := Capital(Extenso(Val(cValor)))
				cVlrCont := cValor + '(' + cExtenso + ')'
			Else
				cVlrCont := cValor
			EndIf

			oModel:SetValue("Z22MASTER", "Z22_XMETXT", ;
				StrTran(cTexto, "%%VALOR%%", cVlrCont))

		EndIf
	EndIf
Return .T.

User Function PMN810C()
	Local cMsg      := ""
	Local cGet1     := ""
	Local cAcao     := ""
	Local cTipo     := ""
	Local cClifor   := ""
	Local oDlg
	Local oGet1
	Local oButton1, oButton2
	Local cFornCli			:= ""

	DbSelectArea("Z22")
	If Z22->(MsSeek(FWxFilial('Z22') + Z22_XCODNO))

		If Z22->Z22_XSTATU == "C"
			MsgInfo("Nota já cancelada.", "Atenção")
			Return
		EndIf

		cTipo   := AllTrim(Z22->Z22_XTP)
		cClifor := (AllTrim(Z22->Z22_XDESTI))
		cFornCli 		:=  IIf(AllTrim(Z22->Z22_XDESTI) == "F","Fornecedor", "Cliente")
		If cTipo == "DN"
			cAcao := "SE1"
		ElseIf (cTipo == "ND" .Or. cTipo == "NC") .And. cClifor == "C"
			cAcao := "SE5"
		ElseIf (cTipo == "ND" .Or. cTipo == "NC") .And. cClifor == "F"
			cAcao := "SE2"
		Else
			cAcao := "[ Ação ] Não identificada — Tipo: '" + cTipo + "' / Clifor: '" + cClifor + "'"
		EndIf

		cMsg := "Cancelamento de Nota — " + AllTrim(Z22->Z22_XCODNO)

		// ?? Dialog ????????????????????????????????????????????????????????????
		DEFINE MSDIALOG oDlg TITLE cMsg FROM 000,000 TO 350,450 COLORS 0,16777215 PIXEL

		// Bloco de informações
		@010,010 SAY oSayNota PROMPT "Nota  : " + AllTrim(Z22->Z22_XCODNO)          	SIZE 300,008 OF oDlg COLORS 0,16777215        PIXEL
		@022,010 SAY oSayTipo PROMPT "Tipo  : " + cTipo + "     Clifor: " + cFornCli 	SIZE 300,008 OF oDlg COLORS 0,16777215        PIXEL

		// Separador visual
		@045,010 SAY oSep     PROMPT Replicate("-", 140)                              SIZE 300,006 OF oDlg COLORS 8421504,16777215  PIXEL

		// Campo de justificativa
		@054,010 SAY oSayJust PROMPT "Justificativa do cancelamento (obrigatório):" SIZE 300,008 OF oDlg COLORS 0,16777215        PIXEL
		@064,010 GET oGet1    VAR cGet1                          SIZE 210,070 MULTILINE OF oDlg                                   PIXEL

		// Botões
		@143,090 BUTTON oButton2 PROMPT "Fechar"    SIZE 055,013 OF oDlg ACTION oDlg:End() PIXEL
		@143,165 BUTTON oButton1 PROMPT "Confirmar" SIZE 055,013 OF oDlg ;
			ACTION ( IIF( Empty(AllTrim(cGet1)), ;
			MsgStop("A justificativa é obrigatória para cancelar a nota.", "Atenção"), ;
			FWMsgRun(, {|| CANCELN(Z22->Z22_XCODNO, cGet1, oDlg, Z22->Z22_XTP,cAcao)}, ;
			"Aguarde", "Cancelando nota...") ) ) PIXEL

		ACTIVATE MSDIALOG oDlg CENTERED

		Z22->(DbCloseArea())
	EndIf

Return


Static Function CANCELN(cNota, cTextoJust, oDlg, cPrefixo, cExec )

	Local cUsuario 	:= __cUserID
	Local cNomeUser := UsrRetName(cUsuario)
	Local cDataHora := DToC(Date()) + " " + Time()
	Local cLog      := " | Cancelado por: " + cNomeUser + " em " + cDataHora
	Local cChave  	:= ""
	Local cParcela 	:= ""
	Local aCab			:= {}

	Private lMsErroAuto     := .F.
	Private lMsHelpAuto     := .T.


	If(Empty(cTextoJust))
		MsgInfo("Informe a justificativa para o cancelamento.", "Atenção")
		Return
	EndIf


	If Empty(cNota)
		MsgInfo("Informe o número da nota a ser cancelada.", "Atenção")
		Return
	EndIf

	If (cExec == 'SE1')
		DbSelectArea('SE1')
		cChave := FWxFilial("SE1") + AvKey(cPrefixo, "E1_PREFIXO") + AvKey(cNota, "E1_NUM") +  AvKey(cParcela,"E1_PARCELA") + "DP"
		SE1->(DbSetOrder(1)) //E1_FILIAL+E1_PREFIXO+E1_NUM+E1_PARCELA+E1_TIPO
		If SE1->(MsSeek(cChave))
			If(Empty(SE1->E1_BAIXA ))
				aAdd(aCab, {"E1_FILIAL"	, SE1->E1_FILIAL				,   Nil})
				aAdd(aCab, {"E1_PREFIXO", SE1->E1_PREFIXO				,  	Nil})
				aAdd(aCab, {"E1_NUM"		, SE1->E1_NUM						,   Nil})
				aAdd(aCab, {"E1_PARCELA", SE1->E1_PARCELA				,  	Nil})
				aAdd(aCab, {"E1_TIPO"		, SE1->E1_TIPO					,	  Nil})
				aAdd(aCab, {"E1_CLIENTE", SE1->E1_CLIENTE				,  	Nil})
				aAdd(aCab, {"E1_LOJA"		, SE1->E1_LOJA					,   Nil})
				aAdd(aCab, {"E1_NATUREZ", SE1->E1_NATUREZ				,  	Nil})
				aAdd(aCab, {"E1_EMISSAO", SE1->E1_EMISSAO				,  	Nil})
				aAdd(aCab, {"E1_VENCTO"	, SE1->E1_VENCTO				,   Nil})
				aAdd(aCab, {"E1_VENCREA", SE1->E1_VENCREA				,  	Nil})
				aAdd(aCab, {"E1_VALOR"	, SE1->E1_VALOR					,   Nil})
				aAdd(aCab, {"E1_HIST"		, SE1->E1_HIST					,   Nil})
				aAdd(aCab, {"E1_MOEDA"	, SE1->E1_MOEDA					,  	Nil})
				aAdd(aCab, {"E1_CCUSTO"	,	SE1->E1_CCUSTO				, 	Nil})



				lMsErroAuto := .F.
				MSExecAuto({|x,y| FINA040(x,y)}, aCab, 5)
				If lMsErroAuto
					Mostraerro()
				EndIf
				DbSelectArea("Z22")
				Z22->(DbSetOrder(1))
				If Z22->(MsSeek(FWxFilial("Z22") + cNota))
					If RecLock('Z22', .F.)
						Z22->Z22_XSTATU := "C"
						Z22->Z22_XHISTO := cTextoJust + cLog
						Z22->(MsUnlock())
					EndIf
					Z22->(DbCloseArea())
					MsgInfo("Nota cancelada com sucesso.", "Atenção")
				EndIf
				SE1->(DbCloseArea())
				Z22->(DbCloseArea())
			Else
				MsgInfo("Título já baixado, não é possível cancelar.", "Atenção")
			EndIf
		EndIf


	ElseIf (cExec == "SE5")
		DbSelectArea("SE5")
		SE5->(dbSetOrder(10))
		SE5->(dbSeek(xFilial("SE5")+cNota))
		aFINA100 := {       {"E5_DATA"          ,SE5->E5_DATA            ,Nil},;
			{"E5_MOEDA"         									,SE5->E5_MOEDA           ,Nil},;
			{"E5_VALOR"         									,SE5->E5_VALOR           ,Nil},;
			{"E5_NATUREZ"       									,SE5->E5_NATUREZ         ,Nil},;
			{"E5_BANCO"         									,SE5->E5_BANCO           ,Nil},;
			{"E5_AGENCIA"       									,SE5->E5_AGENCIA         ,Nil},;
			{"E5_CONTA"         									,SE5->E5_CONTA           ,Nil},;
			{"E5_HISTOR"        									,SE5->E5_HISTOR          ,Nil},;
			{"E5_TIPOLAN"       									,SE5->E5_TIPOLAN         ,Nil}}

		MSExecAuto({|x,y,z| FinA100(x,y,z)},0,aFINA100,6)
		If lMsErroAuto
			MostraErro()
		Else
			DbSelectArea("Z22")
			Z22->(DbSetOrder(1))
			If Z22->(MsSeek(FWxFilial("Z22") + cNota))
				If RecLock('Z22', .F.)
					Z22->Z22_XSTATU := "C"
					Z22->Z22_XHISTO := cTextoJust + cLog
					Z22->(MsUnlock())
				EndIf
				Z22->(DbCloseArea())
				MsgAlert("Cancelamento realizada com sucesso !!!")

			EndIf
			SE5->(DbCloseArea())
			Z22->(DbCloseArea())
		EndIf

	Else
		DbSelectArea("SE2")
		DbSetOrder(1)
		cChave := FWxFilial("SE2") + AvKey(cPrefixo, "E2_PREFIXO") + AvKey(cNota, "E2_NUM") +  AvKey(cParcela,"E2_PARCELA") + "NDF"

		If SE2->(MsSeek(cChave))
			If(!Empty(SE2->E2_BAIXA))
				MsgInfo("Nota já baixada, não é possível cancelar.", "Atenção")
				SE2->(DbCloseArea())
				oDlg:End()
				Return
			EndIf

			aArray := { { "E2_PREFIXO" 	, SE2->E2_PREFIXO , NIL },;
				{ "E2_NUM"     						, SE2->E2_NUM     , NIL } }

			MsExecAuto( { |x,y,z| FINA050(x,y,z)}, aArray,, 5)

			If lMsErroAuto
				MostraErro()
			Else
				DbSelectArea("Z22")
				Z22->(DbSetOrder(1))
				If Z22->(MsSeek(FWxFilial("Z22") + cNota))
					If RecLock('Z22', .F.)
						Z22->Z22_XSTATU := "C"
						Z22->Z22_XHISTO := cTextoJust + cLog
						Z22->(MsUnlock())
					EndIf
					Z22->(DbCloseArea())
					MsgInfo("Nota cancelada com sucesso.", "Atenção")
				EndIf
				SE1->(DbCloseArea())
				Z22->(DbCloseArea())
			Endif
		EndIf





	EndIf
	oDlg:End()
Return


Static function fPreVld(oModel)
	Local lRet := .T.
	Local nOpc := oModel:GetOperation()

	If (nOpc == MODEL_OPERATION_UPDATE)
		lRet := .F.
		ExibeHelp("Help", "Não é possível alterar uma solicitação", "Reprove a solicitação e gere uma nova!")
	EndIf

	If (nOpc == MODEL_OPERATION_UPDATE .And. Z22->Z22_XSTATU == "C")
		lRet := .F.
		ExibeHelp("Help", "Não é possível alterar uma solicitação já cancelada.", "Verifique o status da solicitação antes de tentar alterá-la.")
	ElseIf (nOpc == MODEL_OPERATION_UPDATE .And. Z22->Z22_XSTATU == "F")
		lRet := .F.
		ExibeHelp("Help", "Não é possível alterar uma solicitação já finalizada.", "Solicitações finalizadas não podem ser modificadas.")
	ElseIf (nOpc == MODEL_OPERATION_DELETE .And. Z22->Z22_XSTATU != "P")
		lRet := .F.
		ExibeHelp("Help", "Não é possível excluir uma solicitação já cancelada.", "Solicitações canceladas não podem ser excluídas.")
	EndIf
Return (lRet)


User Function GerarPDF()
	DbSelectArea("Z22")
	If Z22->Z22_XSTATU == "A"
		U_PRL81001()
	Else
		MsgAlert("Documento não aprovado.", "Atenção")
	EndIf
Return


Static Function fCommit()
	Local lCommit := .T.
	Local oModel  := FWModelActive()
	Local cCodNo  := ""
	Local cUser   := oModel:GetValue("Z22MASTER", "Z22_XUSER"		)
	Local cTp     := oModel:GetValue("Z22MASTER", "Z22_XTP"			)
	Local cSolIr  := oModel:GetValue("Z22MASTER", "Z22_XSOLIR"	)
	Local cXtPlan := oModel:GetValue("Z22MASTER", "Z22_XTPLAN"	)
	Local dDtReq  := oModel:GetValue("Z22MASTER", "Z22_XDTREQ"	)
	Local cDesti  := oModel:GetValue("Z22MASTER", "Z22_XDESTI"	)
	Local cCod    := oModel:GetValue("Z22MASTER", "Z22_XCOD"		)
	Local cLoja   := oModel:GetValue("Z22MASTER", "Z22_XLOJA"		)
	Local cXnome  := oModel:GetValue("Z22MASTER", "Z22_XNOME"		)
	Local cXpais  := oModel:GetValue("Z22MASTER", "Z22_XPAIS"		)
	Local cXdescP := oModel:GetValue("Z22MASTER", "Z22_XDESCP"	)
	Local cXcodAs := oModel:GetValue("Z22MASTER", "Z22_XCODAS"	)
	Local cXdesAs := oModel:GetValue("Z22MASTER", "Z22_XDESAS"	)
	Local cXdepa  := oModel:GetValue("Z22MASTER", "Z22_XDEPA"		)
	Local cXdipRo := oModel:GetValue("Z22MASTER", "Z22_XIDPRO"	)
	Local cXtExto := oModel:GetValue("Z22MASTER", "Z22_XTEXTO"	)
	Local cXmetxt := oModel:GetValue("Z22MASTER", "Z22_XMETXT"	)
	Local cXcodSw := oModel:GetValue("Z22MASTER", "Z22_XCODSW"	)
	Local cXmesWi := oModel:GetValue("Z22MASTER", "Z22_XMESWI"	)
	Local nXtcam  := oModel:GetValue("Z22MASTER", "Z22_XTXCAM"	)
	Local cXmoeda := oModel:GetValue("Z22MASTER", "Z22_XMOEDA"	)
	Local nXvlr   := oModel:GetValue("Z22MASTER", "Z22_XVLR"		)
	Local nXvlrCn := oModel:GetValue("Z22MASTER", "Z22_XVLRCN"	)
	Local cXstatu := oModel:GetValue("Z22MASTER", "Z22_XSTATU"	)
	Local cXgera  := oModel:GetValue("Z22MASTER", "Z22_XGERA"		)
	Local cXhisto := oModel:GetValue("Z22MASTER", "Z22_XHISTO"	)
	Local cItemCt := oModel:GetValue("Z22MASTER", "Z22_XITEMC"	)
	Local aDados  := {}
	Local nOperation := oModel:GetOperation()






	If nOperation == MODEL_OPERATION_INSERT
		cCodNo := GetSXENum("Z22","Z22_XCODNO")
		oModel:SetValue("Z22MASTER", "Z22_XCODNO", cCodNo)
		// Monta o array de dados para a requisição
		aAdd(aDados, { "Z22_FILIAL"		, FWxFilial('Z22') 	})
		aAdd(aDados, { "Z22_CODNO"		,  cCodNo    				})
		aAdd(aDados, { "Z22_USER"			,  cUser     				})
		aAdd(aDados, { "Z22_TP"				,  cTp       				})
		aAdd(aDados, { "Z22_SOLIR"		,  cSolIr    				})
		aAdd(aDados, { "Z22_TPLAN"		,  cXtPlan   				})
		aAdd(aDados, { "Z22_DTREQ"		,  dDtReq    				})
		aAdd(aDados, { "Z22_DESTI"		,  cDesti    				})
		aAdd(aDados, { "Z22_COD"			,  cCod      				})
		aAdd(aDados, { "Z22_NOME"			,  cXnome    				})
		aAdd(aDados, { "Z22_PAIS"			,  cXpais    				})
		aAdd(aDados, { "Z22_DESCP"		,  cXdescP   				})
		aAdd(aDados, { "Z22_CODAS"		,  cXcodAs   				})
		aAdd(aDados, { "Z22_DESAS"		,  cXdesAs   				})
		aAdd(aDados, { "Z22_DEPA"			,  cXdepa    				})
		aAdd(aDados, { "Z22_IDPRO"		,  cXdipRo   				})
		aAdd(aDados, { "Z22_TEXTO"		,  cXtExto   				})
		aAdd(aDados, { "Z22_METXT"		,  cXmetxt   				})
		aAdd(aDados, { "Z22_CODSW"		,  cXcodSw   				})
		aAdd(aDados, { "Z22_MESWI"		,  cXmesWi   				})
		aAdd(aDados, { "Z22_TCAM"			,  nXtcam    				})
		aAdd(aDados, { "Z22_MOEDA"		,  cXmoeda   				})
		aAdd(aDados, { "Z22_VLR"			,  nXvlr     				})
		aAdd(aDados, { "Z22_VLRCN"		,  nXvlrCn   				})
		aAdd(aDados, { "Z22_STATU"		,  cXstatu   				})
		aAdd(aDados, { "Z22_GERA"			,  cXgera    				})
		aAdd(aDados, { "Z22_HISTO"		,  cXhisto   				})
		aadd(aDados, { "APROV"				,	 " " 			 				})
		aadd(aDados, { "Z22_XITEMC"		,	 cItemCt 			 		})
		aadd(aDados, { "Z22_LOJA"			,	 cLoja 			 			})

		If FWFormCommit(oModel)
			U_PMN81002("POST", aDados)
			ConfirmSx8()
			lCommit := .T.
		EndIf
	EndIf

	If nOperation == MODEL_OPERATION_UPDATE

		lCommit := FWFormCommit(oModel)
	EndIf

	If nOperation == MODEL_OPERATION_DELETE
		lCommit := FWFormCommit(oModel)
	EndIf

Return lCommit
