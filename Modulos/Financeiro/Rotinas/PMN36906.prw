#include "totvs.ch"
#include "fwmvcdef.ch"
#include "fweditpanel.ch"
#include "TBICONN.ch"

#define ROTINA_FILE				"PMN36906.prw"
#define VERSAO_ROTINA			"V" + Trim(AllToChar(GetAPOInfo(ROTINA_FILE)[04])) + "-" + Trim(AllToChar(GetAPOInfo(ROTINA_FILE)[05])) + "[" + Trim(AllToChar(GetAPOInfo(ROTINA_FILE)[03])) + "]"

#define ALIAS_FORM0 			"Z12"
#define MODELO					"PMN36906"
#define ID_MODEL				"PM36906M"
#define TITULO_MODEL			"FIDC - Histórico - " + SubStr(VERSAO_ROTINA,1,17)
#define TITULO_VIEW				TITULO_MODEL
#define ID_MODEL_FORM			ALIAS_FORM0+"FORM0"
#define ID_VIEW_FORM			"VIEW_FORM0"
#define PREFIXO_ALIAS_FORM0		Right(ALIAS_FORM0,03)

/*/{Protheus.doc} PMN36906

Rotina de manutenção/visualização do histórico de integração com a Integral Trust

@type function
@author Gabriel Pereira Santos - CRM Services
@since 16/04/2025
@version P12
@database MSSQL,Oracle

@param [aAutoCab], array, Array com os Dados do Cabeçalho no Formato de Rotina Automática (Vide Campos de Cabeçalho na Interface)
@param [nOperacao], numeric, Operação a ser realizada, sendo 3=Inclusão, 4=Alteração, 5=Exclusão
/*/
User Function PMN36906(aAutoCab,nOperacao)
	Local cAliasForm 		:= ALIAS_FORM0           as character
	Local cModelo			:= MODELO                as character
	Local cTitulo			:= TITULO_MODEL          as character
	Local bKeyCTRL_X		:= {|| }                 as codeblock
	Local bFecharEdicao		:= {|| ( oView := FwViewActive(), Iif( Type("oView") == "O" , oView:ButtonCancelAction() , .F. ) ) } as codeblock
	Local cCpoStatus	    := PREFIXO_ALIAS_FORM0+'_STATUS'
	Local lRet              := .T.

	Private oFwMBrowse		:= Nil																as object
	Private lAutoPM369		:= ( ValType(aAutoCab) == "A" )	as logical

	If ( lAutoPM369 )
		lRet := runAutoExecute(aAutoCab,nOperacao)
	Else
		If ( FwAliasInDic(cAliasForm) )
			Private aRotina	:= MenuDef() as array

			oFwMBrowse := FWMBrowse():New()
			oFwMBrowse:SetAlias(cAliasForm)
			oFwMBrowse:SetDescription(cTitulo)
			oFwMBrowse:SetMenuDef(cModelo)

			oFwMBrowse:SetLocate()
			oFwMBrowse:SetAmbiente(.F.)
			oFwMBrowse:SetWalkthru(.T.)
			oFwMBrowse:SetDetails(.T.)
			oFwMBrowse:SetSizeDetails(60)
			oFwMBrowse:SetSizeBrowse(40)

			oFwMBrowse:SetCheckLoop( {|| .F. })

			oFwMBrowse:SetCacheView(.T.)

			oFwMBrowse:AddLegend( cCpoStatus + " == '1'", "YELLOW" , "Aguardando", '1')
			oFwMBrowse:AddLegend( cCpoStatus + " == '3'", "RED", "Erro", '1')
			oFwMBrowse:AddLegend( cCpoStatus + " == '2'", "GREEN" , "Sucesso", '1')
			oFwMBrowse:AddLegend( cCpoStatus + " == '4'", "GRAY" , "Reprocessado", '1')

			oFwMBrowse:SetAttach( .T. )
			oFwMBrowse:SetOpenChart( .T. )

			bKeyCTRL_X	:= SetKey( K_CTRL_X, bFecharEdicao )

			oFwMBrowse:Activate()

			SetKey( K_CTRL_X, bKeyCTRL_X )
		Else
			MsgStop("Atenção! Alias da Tabela '" + cAliasForm + "' não encontrado nesse grupo de empresa.", "HPE")
		Endif
	EndIf

Return lRet

/*
	Função que Define o Modelo de Dados do Cadastro
*/
Static Function ModelDef() as object
	Local cIDModel			    := ID_MODEL
	Local cTitulo			    := TITULO_MODEL
	Local cIDModelForm		    := ID_MODEL_FORM
	Local cAliasForm 		    := ALIAS_FORM0
	Local oStructForm 		    := Nil
	Local oModel 			    := Nil
	Local bActivate			    := {|oModel| activeForm(oModel) }
	Local bCommit			    := {|oModel| saveForm(oModel)}
	Local bPosVld 				:= {|oModel| fPosVld(oModel)}

	Local cPrefForm			    := PREFIXO_ALIAS_FORM0
	Local cCpoFilial		    := cPrefForm+"_FILIAL"
	Local cCpoDoc		        := cPrefForm+"_DOC"
	Local cCpoSerie		        := cPrefForm+"_SERIE"

	oStructForm    := FWFormStruct( 1, cAliasForm )

	oModel	:= MPFormModel():New(cIdModel,/*bPreValidacao*/,bPosVld,bCommit,/*bCancel*/)

	oModel:AddFields( cIDModelForm, /*cOwner*/, oStructForm,/*bPreValidacao*/,/*bPosValidacao*/,/*bCarga*/)

	oModel:SetPrimaryKey( { cCpoFilial, cCpoDoc,  cCpoSerie} )
	oModel:SetActivate(bActivate)
	oModel:SetDescription(cTitulo)
	oModel:GetModel(cIDModelForm):SetDescription(cTitulo)

Return oModel

/*
	Função que Cria a Interface do Cadastro
*/
Static Function ViewDef() as object
	Local cModelo				:= MODELO
	Local cIDModelForm			:= ID_MODEL_FORM
	Local cID0ViewForm			:= ID_VIEW_FORM
	Local cAliasForm 			:= ALIAS_FORM0
	Local oModel 				:= Nil
	Local oStructForm			:= Nil
	Local oView					:= Nil

	oModel 			:= FWLoadModel( cModelo )

	oStructForm    	:= FWFormStruct( 2, cAliasForm )

	oView 			:= FWFormView():New()

	oView:SetModel(oModel)

	oView:AddField(cID0ViewForm,oStructForm,cIDModelForm)

	oView:CreateHorizontalBox("SUPERIOR",100)

	oView:SetOwnerView( cID0ViewForm,"SUPERIOR" )

	oView:EnableTitleView(cID0ViewForm,"Log de Integração")

	/*
	 FF_LAYOUT_VERT_DESCR_TOP - Vertical com descrição acima do get
	 FF_LAYOUT_VERT_DESCR_LEFT - Vertical com descrição a esquerda
	 FF_LAYOUT_HORZ_DESCR_TOP - Horizontal com descrição acima do get
	 FF_LAYOUT_HORZ_DESCR_LEFT - Horizontal com descrição a esquerda           
	*/
	oView:SetViewProperty(cID0ViewForm,"SETLAYOUT",{ FF_LAYOUT_VERT_DESCR_TOP , 5 } )

Return oView

/*
	Função que Monta o Menu da Rotina do Cadastro
*/
Static Function MenuDef()
	Local cModelo	:= MODELO
	Local aRotina 	:= {}

	ADD OPTION aRotina TITLE 'Visualizar'           		ACTION 'VIEWDEF.' + cModelo         OPERATION 2 ACCESS 0
	ADD OPTION aRotina TITLE "Reproc. Doc."                  ACTION 'u_PMN36909'                OPERATION 4 ACCESS 0
	ADD OPTION aRotina TITLE "Excluir Doc."                  ACTION 'VIEWDEF.' + cModelo        OPERATION 5 ACCESS 0

Return aRotina

/*
	Função de Validação executada na Ativação do Modelo
*/
Static Function activeForm(oModel)
	Local lRet				:= .T.

Return lRet

/*
	Função para Salvar os Dados do Cadastro usando MVC
*/
Static Function saveForm(oModel as object) as logical
	Local lRet 			:= .T.						as logical

	FWModelActive(oModel)
	lRet := FWFormCommit(oModel)

Return lRet

/*
    Rotina automática para manipulação do cadastro.
*/
Static Function runAutoExecute(aAutoCab as array, nOperacao as numeric) as logical
	Local cModelo		:= MODELO
	Local cAliasForm    := ALIAS_FORM0 as character
	Local cIDModelForm  := ID_MODEL_FORM as character
	Local oModel        := FWLoadModel(cModelo) as object
	Local aAuto         := {} as array
	Local cErro         := "" as character
	Local lSeek         := .T. as logical
	Local lRet          := .F. as logical

	Private aRotina	    := MenuDef() as array

	Default aAutoCab    := {}
	Default nOperacao   := 3

	If ( podeExecutar(aAutoCab, @cErro) )

		aAdd(aAuto, {cIDModelForm, aAutoCab})
		lRet := FWMVCRotAuto(oModel, cAliasForm, nOperacao, aAuto, lSeek, .F.)

	EndIf

	If lRet
		lMsErroAuto := .F.
	Else
		lMsErroAuto := .T.
		cErro := getError(oModel)
	EndIf

	If !( lRet )
		addLogs(cErro)
	EndIf

Return lRet

/*
    Verifica se pode Executar
*/
Static Function podeExecutar(aAutoCab as array, cErro as character) as logical
	Local lRet := .F. as logical

	Begin Sequence

		If ( Len(aAutoCab) == 0 )
			cErro := "Falha na Carga dos Dados de Cabeçalho."
			Break
		EndIf

		lRet := .T.

	End Sequence

	If !lRet
		FwAlertError(cErro)
	EndIf

Return lRet

/*
    Captura o erro que ocorreu no processamento da rotina automática
*/
Static Function getError(oModel)
	Local aErro := oModel:GetErrorMessage()

	If Len(aErro) > 0
		cErro := aErro[6]
	ElseIf Len(GetAutoGRLog()) > 0
		cErro := GetAutoGRLog()[1]
	EndIf

Return cErro

/*
	Tratamento de Logs para Rotina Automática e pela Interface com Solução
*/
Static Function addLogs(cLogs,cSolucao,lRet)
	Local aSolucao 	:= {}

	Default lRet	:= .F.

	If (!( lRet ))
		If (!Empty(cSolucao))
			aAdd( aSolucao , cSolucao )
		EndIf
		Help(,,"HELP " + ProcName(1),,cLogs,1,0, Nil, Nil, Nil, Nil, Nil, aSolucao )
		AutoGrLog(cLogs)

		If Type("cError") == "C"
			cError := cLogs
		EndIf
	EndIf

Return

/*
    Função genérica de testes de processamento
*/
User Function tstPMN36906()
	Local lRet      := .F.
	Local aAutoCab  := {}

	PREPARE ENVIRONMENT EMPRESA "01" FILIAL "01020011"


	dbSelectArea("Z12")
	Z12->(DbSetOrder(2))
	Z12->(DbGoTo(117))

	aAdd(aAutoCab, {"Z12_FILIAL",   xFilial("Z12")})
	aAdd(aAutoCab, {"Z12_DOC",      "000000042"})
	aAdd(aAutoCab, {"Z12_SERIE",    "001"})
	aAdd(aAutoCab, {"Z12_CLIENT",   "999999999"})
	aAdd(aAutoCab, {"Z12_LOJA",     "01"})
	aAdd(aAutoCab, {"Z12_PREFIX",   "001"})
	aAdd(aAutoCab, {"Z12_NUMERO",   "000000042"})
	aAdd(aAutoCab, {"Z12_PARCEL",   "01"})
	aAdd(aAutoCab, {"Z12_TIPO",     "NF"})
	aAdd(aAutoCab, {"Z12_PRODUT",   "999999999999999999"})
	aAdd(aAutoCab, {"Z12_INTEGR",   "1"})
	aAdd(aAutoCab, {"Z12_STATUS",   "2"})
	aAdd(aAutoCab, {"Z12_SERVIC",   "1"})
	aAdd(aAutoCab, {"Z12_FIDC",     "1"})
	aAdd(aAutoCab, {"Z12_DTINC",    Date()})
	aAdd(aAutoCab, {"Z12_HRINC",    left(Time(),5)})
	aAdd(aAutoCab, {"Z12_DTPROC",   Date()})
	aAdd(aAutoCab, {"Z12_HRPROC",   left(Time(),5)})
	aAdd(aAutoCab, {"Z12_ORIGEM",   "TESTE"})
	aAdd(aAutoCab, {"Z12_ARQUIV",   ""})
	aAdd(aAutoCab, {"Z12_DADOS",    ""})
	aAdd(aAutoCab, {"Z12_LOG",      ""})
	aAdd(aAutoCab, {"Z12_USER",     "Admin"})

	MSExecAuto({|x,y| u_PMN36906(x,y)}, aAutoCab,4)
	RESET ENVIRONMENT

Return lRet
/* 
	Funções posvalid
*/
Static Function fPosVld(oModel)
	Local aArea 	:= GetArea()
	Local cIDModelForm  := ID_MODEL_FORM as character		
	Local cIntegr       := ""
	Local cStatus       := ""
	Local cServic       := ""
	Local lRet  	    := .T.
	cIntegr := oModel:GetValue(cIDModelForm, "Z12_INTEGR")
	cStatus := oModel:GetValue(cIDModelForm, "Z12_STATUS")
	cServic := oModel:GetValue(cIDModelForm, "Z12_SERVIC")

	if oModel:GetOperation() == MODEL_OPERATION_DELETE

		If cIntegr=="1" .and. cStatus=="1" .and. cServic=="1"

			SE1->(DBSetOrder(1))
			If SE1->(dbSeek(Z12->Z12_FILIAL+Z12->Z12_PREFIX+Z12->Z12_NUMERO+Z12->Z12_PARCEL+Z12->Z12_TIPO))

				RecLock("SE1", .F.)
				SE1->E1_STPROC := ""
				SE1->E1_DTPROC := SToD("") 
				SE1->E1_HRPROC := ""
				SE1->E1_USPROC := ""
				SE1->(MsUnLock())

			EndIf

		Else
			Help(NIL ,NIL, 'Help',NIL, "Exclusão Doc.", 1, 0 , NIL, NIL, NIL, NIL, NIL, {"Não é permitido excluir Doc. já enviado para a Integral Trust."} )
			lRet := .F.
		EndIf
	endif

	RestArea(aArea)

Return lRet
