#include "totvs.ch"
#include "fwmvcdef.ch"
#include "fweditpanel.ch"

/*/{Protheus.doc} PMN36901
Tela de cadastro FDIC - FUNDO DE INVESTIMENTOS 
@type function
@version 1.0
@author Jair Matos - CRM Consultoria
@since 07/04/2025
/*/

#define ROTINA_FILE             "PMN36901.prw"
#define VERSAO_ROTINA           "V" + Trim(AllToChar(GetAPOInfo(ROTINA_FILE)[04])) + "-" + Trim(AllToChar(GetAPOInfo(ROTINA_FILE)[05])) + "[" + Trim(AllToChar(GetAPOInfo(ROTINA_FILE)[03])) + "]"

#define ALIAS_FORM0             "Z00"
#define ALIAS_GRID0            ALIAS_FORM0
#define MODELO                  "PMN36901"
#define ID_MODEL                "PMN3690M"
#define TITULO_MODEL            "FIDC - FUNDO DE INVESTIMENTOS "
#define TITULO_VIEW             TITULO_MODEL
#define ID_MODEL_FORM0          ALIAS_FORM0 + "FORM0"
#define ID_MODEL_GRID0          ALIAS_GRID0 + "GRID0"
#define ID_VIEW_FORM0           "VIEW_FORM0"
#define ID_VIEW_GRID0           "VIEW_GRID0"
#define PREFIXO_ALIAS_FORM0     Right(ALIAS_FORM0, 03)
#define PREFIXO_ALIAS_GRID0     Right(ALIAS_GRID0, 03)

#define TYPE_HEADER             1
#define TYPE_ITEMS              2
#define RELATION_FIELD_BRANCH   1
#define RELATION_CONTENT        2

User Function PMN36901(aAutoCab, nOperacao)
	Local oFwMBrowse    := Nil as object
	Local cAliasForm    := ALIAS_FORM0 as character
	Local cModel        := MODELO as character
	Local cTitle        := TITULO_MODEL as character
	Local bKeyCTRL_X    := {|| } as codeblock
	Local bFecharEdicao := {|| ( oView := FwViewActive(), IIF( Type("oView") == "O" , oView:ButtonCancelAction() , .F. ) ) } as codeblock
	Local lRet          := .F. as logical

	If ( ValType(aAutoCab) == "A" .and. ValType(aAutoItens) == "A" )
		lRet := namespace.u_runAutoExecute(aAutoCab, aAutoItens, nOperacao)
	Else
		If ( FwAliasInDic(cAliasForm) )
			Private aRotina := MenuDef()

			oFwMBrowse := FWMBrowse():New()
			oFwMBrowse:SetAlias(cAliasForm)
			oFwMBrowse:SetDescription( cTitle )
			oFwMBrowse:SetMenuDef( cModel )

			oFwMBrowse:SetLocate()
			oFwMBrowse:SetAmbiente( .F. )
			oFwMBrowse:SetWalkthru( .T. )
			oFwMBrowse:SetDetails( .T. )
			oFwMBrowse:SetSizeDetails( 60 )
			oFwMBrowse:SetSizeBrowse( 40 )

			oFwMBrowse:SetCacheView( .T. )

			oFwMBrowse:SetAttach( .T. )
			oFwMBrowse:SetOpenChart( .T. )

			bKeyCTRL_X := SetKey( K_CTRL_X, bFecharEdicao )

			oFwMBrowse:Activate()

			SetKey( K_CTRL_X, bKeyCTRL_X )
		Else
			MsgStop( "Atenção! Alias da Tabela " + cAliasForm + " não encontrado nesse grupo de empresa.", "HPE" )
		EndIf
	EndIf

Return lRet

/*
    Função que Monta o Menu da Rotina do Cadastro
*/
Static Function MenuDef()
	Local cModel  := MODELO as character
	Local aRotina  := {} as array

	ADD OPTION aRotina TITLE "Visualizar" ACTION "VIEWDEF." + cModel    OPERATION 2 ACCESS 0
	ADD OPTION aRotina TITLE "Incluir"    ACTION "VIEWDEF." + cModel    OPERATION 3 ACCESS 0
	ADD OPTION aRotina TITLE "Alterar"    ACTION "VIEWDEF." + cModel    OPERATION 4 ACCESS 0
	ADD OPTION aRotina TITLE "Excluir"    ACTION "VIEWDEF." + cModel    OPERATION 5 ACCESS 0
	ADD OPTION aRotina TITLE "Clientes"   ACTION "u_PMN36923"    		OPERATION 8 ACCESS 0

Return aRotina
/*
    Função que define o Modelo de Dados do Cadastro
*/
Static Function ModelDef()
	Local cIDModel      := ID_MODEL as character
	Local cTitle        := TITULO_MODEL as character
	Local cIDModelForm  := ID_MODEL_FORM0 as character
	Local cIDModelGrid  := ID_MODEL_GRID0 as character
	Local cAliasForm    := ALIAS_FORM0 as character
	Local cAliasGrid    := ALIAS_GRID0 as character
	Local oStructForm   := Nil as object
	Local oStructGrid   := Nil as object
	Local oModel        := Nil as object
	Local cHeaderFields := "" as character
	Local aPrimaryKey   := {} as array
	Local aRelations    := {} as array
	Local aUniqueLine   := {} as array
	Local aNoCopy       := {} as array
	Local aFields       := {} as array
	Local bPosVld 		:= {|oModel| fPosVld(oModel)}

	loadConfig( @cHeaderFields, @aPrimaryKey )

	oStructForm := FWFormStruct( 1, cAliasForm, {|cFieldName| AllTrim(cFieldName) + "|" $ cHeaderFields} )
	oStructGrid := FWFormStruct( 1, cAliasGrid )
	oModel      := MPFormModel():New( cIdModel, /*bPreValidacao*/, bPosVld , /*bCommit*/, /*bCancel*/ )
	aFields     := oStructForm:GetFields()

	aEval( aPrimaryKey, {|cFieldName| oStructGrid:SetProperty( cFieldName, MODEL_FIELD_OBRIGAT, .F. )} )
	aEval( aPrimaryKey, {|cFieldName| oStructGrid:SetProperty( cFieldName, MODEL_FIELD_INIT, {|| "" } )} )

	aPrimaryKey := {}
	aEval( aFields, {|aField| IIF(!aField[MODEL_FIELD_VIRTUAL], aAdd(aPrimaryKey, aField[MODEL_FIELD_IDFIELD]), Nil)} )

	loadConfig( Nil, aPrimaryKey, @aUniqueLine, @aRelations, @aNoCopy )

	aEval( aUniqueLine, {|cFieldName| aAdd(aPrimaryKey, cFieldName)} )

	//Carga por demanda devido performance
	oModel:SetOnDemand()

	oModel:AddFields( cIDModelForm, /*cOwner*/, oStructForm, /*bPreValidacao*/, /*bPosValidacao*/, /*bCarga*/ )

	oModel:AddGrid( cIDModelGrid, cIDModelForm, oStructGrid, /*bLinePre*/, /*bLinePost*/, /*bPreVal*/, /*bPosVal*/ )
	oModel:SetRelation( cIDModelGrid, aRelations, (cAliasGrid)->(IndexKey(1)) )
	oModel:GetModel(cIDModelGrid):SetUniqueLine( aUniqueLine )

	oModel:SetPrimaryKey( aPrimaryKey )
	oModel:SetDescription( cTitle )
	oModel:GetModel(cIDModelForm):SetDescription( cTitle )
	oModel:GetModel(cIDModelForm):SetFldNoCopy( aNoCopy )

Return oModel

/*
    Função que Cria a Interface do Cadastro
*/
Static Function ViewDef()
	Local cModel        := MODELO as character
	Local cIDModelForm  := ID_MODEL_FORM0 as character
	Local cIDModelGrid  := ID_MODEL_GRID0 as character
	Local cIDViewForm   := ID_VIEW_FORM0 as character
	Local cIDViewGrid   := ID_VIEW_GRID0 as character
	Local cAliasForm    := ALIAS_FORM0 as character
	Local cAliasGrid    := ALIAS_GRID0 as character
	Local nOperation    := 0 as numeric
	Local oModel        := Nil as object
	Local oStructForm   := Nil as object
	Local oStructGrid   := Nil as object
	Local oView         := Nil as object
	Local cHeaderFields := "" as character
	Local aPrimaryKey   := {} as array

	loadConfig( @cHeaderFields, @aPrimaryKey )

	oModel      := FWLoadModel( cModel )
	nOperation  := oModel:GetOperation()
	oStructForm := FWFormStruct( 2, cAliasForm, {|cFieldName| AllTrim(cFieldName) + "|" $ cHeaderFields} )
	oStructGrid := FWFormStruct( 2, cAliasGrid )
	oView       := FWFormView():New()

	aEval( aPrimaryKey, {|cFieldName| oStructGrid:RemoveField(cFieldName)} )

	oView:SetModel( oModel )

	oView:AddField( cIDViewForm, oStructForm, cIDModelForm )

	oView:AddGrid( cIDViewGrid, oStructGrid, cIDModelGrid )

	oView:SetViewProperty( cIDViewForm, "SETLAYOUT", { FF_LAYOUT_VERT_DESCR_TOP, 5 } )
	oView:SetViewProperty( cIDViewGrid, "ENABLENEWGRID" )
	If ( nOperation == MODEL_OPERATION_INSERT ) .or. ( nOperation == MODEL_OPERATION_UPDATE )
		oView:SetViewProperty( cIDViewGrid, "ENABLEDGRIDDETAIL", {25} )
	EndIf
	oView:SetViewProperty( cIDViewGrid, "GRIDFILTER")
	oView:SetViewProperty( cIDViewGrid, "GRIDSEEK")

	oView:CreateHorizontalBox( "SUPERIOR", 60 )
	oView:CreateHorizontalBox( "INFERIOR", 40 )

	oView:SetOwnerView( cIDViewForm, "SUPERIOR" )
	oView:SetOwnerView( cIDViewGrid, "INFERIOR" )

Return oView

/*
    Definição dos campos do cabeçalho, da linha única e do relacionamentos
*/
Static Function loadConfig(cHeaderFields as character, aHeader as array, aUniqueLine as array, aRelations as array, aNoCopy as array)
	Local cAliasForm    := ALIAS_FORM0 as character
	Local cPrefForm     := PREFIXO_ALIAS_FORM0 as character
	Local cCpoFilial    := cPrefForm + "_FILIAL" as character
	Local cCpoCodigo    := cPrefForm + "_CODIGO" as character
	Local cCpoDescri    := cPrefForm + "_DESCRI" as character
	Local cCpoTipo      := cPrefForm + "_TIPO" as character
	Local nCpoVlr       := cPrefForm + "_VALOR" as numeric
	Local dCpoEnv       := cPrefForm + "_DENVIO" as date
	Local dCpoRet       := cPrefForm + "_DRETOR" as date
	Local dCpoPgt       := cPrefForm + "_DPAGTO" as date
	Local cCpoEnv       := cPrefForm + "_SEQENV" as character
	Local cCpoRet       := cPrefForm + "_SEQRET" as character
	Local cCpoPgt       := cPrefForm + "_SEQPGT" as character
	Local cCpoARem      := cPrefForm + "_ARQREM" as character
	Local cCpoARet      := cPrefForm + "_ARQRET" as character
	Local cCpoAPag      := cPrefForm + "_ARQPAG" as character
	Local cCpoMarc      := cPrefForm + "_CODMAR" as character

	Default cHeaderFields := ""
	Default aHeader       := {}
	Default aRelations    := {}
	Default aUniqueLine   := {}
	Default aNoCopy       := {}

	If ( Empty(aHeader) )
		aAdd( aHeader, cCpoFilial )
		aAdd( aHeader, cCpoCodigo )
		aAdd( aHeader, cCpoDescri )
		aAdd( aHeader, cCpoTipo )
		aAdd( aHeader, nCpoVlr )
		aAdd( aHeader, dCpoEnv )
		aAdd( aHeader, dCpoRet )
		aAdd( aHeader, dCpoPgt )
		aAdd( aHeader, cCpoEnv )
		aAdd( aHeader, cCpoRet )
		aAdd( aHeader, cCpoPgt )
		aAdd( aHeader, cCpoARem)
		aAdd( aHeader, cCpoARet)
		aAdd( aHeader, cCpoAPag)
		aAdd( aHeader, cCpoMarc)
	EndIf

	If ( Empty(aRelations) )
		aEval(aHeader, {|cFieldName| aAdd(aRelations, {cFieldName, cFieldName})})
		aRelations[RELATION_FIELD_BRANCH, RELATION_CONTENT] := "FWxFilial('" + cAliasForm + "')"
	EndIf

	cHeaderFields := IIF( Empty(cHeaderFields), ArrTokStr(aHeader) + "|", cHeaderFields )

Return
/* 
	Funções posvalid
*/
Static Function fPosVld(oModel)
	Local aArea 	:= GetArea()
	Local lRet  	:= .T.
	Local cSeqEnv 	:= ""
	Local cSeqRet 	:= ""
	Local cSeqPgt 	:= ""
	Local cQuery	:= "" as character
	Local cAlias	:= ""  as character
	Local cMsg		:= 'O FIDC numero '+Z00->Z00_CODIGO+' não pode ser excluido pois tem vinculo com Clientes.'
	Local cMsg1		:= 'Realizar a alteração / exclusão dos Clientes na tela de FIDC X Clientes antes de excluir o FIDC.'
	Local cMsgRet	:= ""
	Local cIDModelForm  := ID_MODEL_FORM0 as character

	if oModel:GetOperation() == MODEL_OPERATION_DELETE

		dbselectarea("Z36")
		Z36->(dbSetOrder(1))
		If Z36->(dbSeek(FwXFilial("Z36") +Z00->Z00_CODIGO))
			Help(NIL ,NIL, 'Help',NIL, cMsg, 1, 0 , NIL, NIL, NIL, NIL, NIL, {cMsg1} )
			lret := .F.
		Endif

	elseif oModel:GetOperation() == MODEL_OPERATION_INSERT

		cSeqEnv := oModel:GetValue(cIDModelForm, "Z00_ARQREM")
		cSeqRet := oModel:GetValue(cIDModelForm, "Z00_ARQRET")
		cSeqPgt := oModel:GetValue(cIDModelForm, "Z00_ARQPAG")

		cQuery := " SELECT Z00_CODIGO,Z00_ARQREM,Z00_ARQRET,Z00_ARQPAG	"										    + CRLF
		cQuery += " FROM  " + RetSqlTab("Z00")                           											+ CRLF
		cQuery += " WHERE " + RetSqlFil("Z00")                           											+ CRLF
		cQuery += " AND   " + RetSqlDel("Z00")                            											+ CRLF
		cQuery += " AND (Z00_ARQREM = '"+cSeqEnv+"' or Z00_ARQRET = '"+cSeqRet+"' or Z00_ARQPAG = '"+cSeqPgt+"') " 	+ CRLF

		cQuery := ChangeQuery(cQuery)

		cAlias   := MpSysOpenQuery(cQuery)

		dbSelectArea(cAlias)

		If ( (cAlias)->(!EOF()) )
			If cSeqEnv==(cAlias)->Z00_ARQREM
				cMsgRet:= "Arquivo de Envio "+Alltrim((cAlias)->Z00_ARQREM)+ " já existe no FIDC "+(cAlias)->Z00_CODIGO+CRLF
			EndIf
			If cSeqRet==(cAlias)->Z00_ARQRET
				cMsgRet:= "Arquivo de Retorno "+Alltrim((cAlias)->Z00_ARQRET)+ " já existe no FIDC "+(cAlias)->Z00_CODIGO+CRLF
			EndIf
			If cSeqPgt==(cAlias)->Z00_ARQPAG
				cMsgRet:= "Arquivo de pagamento "+Alltrim((cAlias)->Z00_ARQPAG)+ " já existe no FIDC "+(cAlias)->Z00_CODIGO+CRLF
			EndIf

			Help(NIL ,NIL, 'Help',NIL, cMsgRet, 1, 0 , NIL, NIL, NIL, NIL, NIL, {"Verifique e modifique o nome do arquivo. Nomes de arquivos não podem ser iguais."} )
			lRet := .F.
		EndIf

	endif

	RestArea(aArea)

Return lRet
