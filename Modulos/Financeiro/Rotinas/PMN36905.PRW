#include "totvs.ch"
#include "fwmvcdef.ch"
#include "fweditpanel.ch"

/*/{Protheus.doc} PMN36905
Tela de cadastro de Tipos de Solicitação
@type function
@version 1.0
@author CRM Consultoria - Jair Matos
@since 16/04/2025
/*/
#define ROTINA_FILE             "PMN36905.prw"
#define ALIAS_FORM0             "Z10"
#define MODELO                  "PMN36905"
#define ID_MODEL                "PMN36905"
#define TITULO_MODEL            "Tipos de Solicitação"
#define TITULO_VIEW             TITULO_MODEL
#define ID_MODEL_FORM0          ALIAS_FORM0 + "FORM0"
#define ID_VIEW_FORM0           "VIEW_FORM0"
#define PREFIXO_ALIAS_FORM0     Right(ALIAS_FORM0, 03)

User Function PMN36905()
	Local oFwMBrowse    := Nil as object
	Local cAliasForm    := ALIAS_FORM0 as character
	Local cModel        := MODELO as character
	Local cTitle        := TITULO_MODEL as character
	Local lRet          := .F. as logical

	If ( FwAliasInDic(cAliasForm) )
		Private aRotina := MenuDef()

		oFwMBrowse := FWMBrowse():New()
		oFwMBrowse:SetAlias( cAliasForm )
		oFwMBrowse:SetDescription( cTitle )
		oFwMBrowse:SetMenuDef( cModel )

		oFwMBrowse:SetLocate()
		oFwMBrowse:SetAmbiente( .F. )
		oFwMBrowse:SetWalkthru( .T. )
		oFwMBrowse:SetDetails( .T. )
		oFwMBrowse:SetSizeDetails( 60 )
		oFwMBrowse:SetSizeBrowse( 40 )
		oFwMBrowse:SetCacheView( .T. )
		oFwMBrowse:SetOpenChart( .T. )

		oFwMBrowse:Activate()

	Else
		MsgStop( "Atenção! Alias da Tabela " + cAliasForm + " não encontrado nesse grupo de empresa.", "HPE" )
	EndIf

Return lRet

/*
    Função que Monta o Menu da Rotina do Cadastro
*/
Static Function MenuDef()
	Local aRotina  := {} as array

	ADD OPTION aRotina TITLE "Pesquisar"  ACTION "PesqBrw"		    OPERATION 0	ACCESS 0 //"Pesquisar"
	ADD OPTION aRotina TITLE 'Visualizar' ACTION 'VIEWDEF.PMN36905' OPERATION 1 ACCESS 0 //OPERATION 1
	ADD OPTION aRotina TITLE 'Incluir'    ACTION 'VIEWDEF.PMN36905' OPERATION 3 ACCESS 0 //OPERATION 3
	ADD OPTION aRotina TITLE 'Alterar'    ACTION 'VIEWDEF.PMN36905' OPERATION 4 ACCESS 0 //OPERATION 4
	ADD OPTION aRotina TITLE 'Excluir'    ACTION 'VIEWDEF.PMN36905' OPERATION 5 ACCESS 0 //OPERATION 5

Return aRotina

/*
    Função que Define o Modelo de Dados do Cadastro
*/
Static Function ModelDef()
	Local cIDModel      := "PMN3697M" as character
	Local cTitle        := TITULO_MODEL as character
	Local cIDModelForm  := ID_MODEL_FORM0 as character
	Local cAliasForm    := ALIAS_FORM0 as character
	Local oStructForm   := Nil as object
	Local oModel        := Nil as object
	Local aPrimaryKey   := {} as array
	Local aNoCopy       := {} as array
	Local bPosVld 		:= {|oModel| fVldInc(oModel)}

	loadConfig( @aPrimaryKey, @aNoCopy )

	oStructForm := FWFormStruct( 1, cAliasForm )
	oModel      := MPFormModel():New( cIdModel,,bPosVld)

	oModel:SetOnDemand()
	oModel:AddFields( cIDModelForm,, oStructForm,,,)
	oModel:SetPrimaryKey( aPrimaryKey )
	oModel:SetDescription( cTitle )
	oModel:GetModel(cIDModelForm):SetDescription( cTitle )
	oModel:GetModel(cIDModelForm):SetFldNoCopy( aNoCopy )
	oStructForm:SetProperty( 'Z10_TIPO', MODEL_FIELD_OBRIGAT, .T. )
	oStructForm:SetProperty('Z10_TIPO', MODEL_FIELD_WHEN, FwBuildFeature(STRUCT_FEATURE_WHEN,   'INCLUI')) 

Return oModel

/*
    Função que Cria a Interface do Cadastro
*/
Static Function ViewDef()
	Local cModel       := MODELO as character
	Local cIDModelForm := ID_MODEL_FORM0 as character
	Local cIDViewForm  := ID_VIEW_FORM0 as character
	Local cAliasForm   := ALIAS_FORM0 as character
	Local oModel       := Nil as object
	Local oStructForm  := Nil as object
	Local oView        := Nil as object

	oModel      := FWLoadModel( cModel )

	oStructForm := FWFormStruct( 2, cAliasForm )
	oView       := FWFormView():New()

	oView:SetModel( oModel )

	oView:AddField( cIDViewForm, oStructForm, cIDModelForm )

	oView:SetViewProperty( cIDViewForm, "SETLAYOUT", { FF_LAYOUT_VERT_DESCR_TOP, 5 } )

Return oView

/*
    Definição dos campos do cabeçalho, da linha única e do relacionamentos
*/
Static Function loadConfig(aHeader as array, aNoCopy as array)
	Local cPrefForm   := PREFIXO_ALIAS_FORM0 as character
	Local cCpoFilial  := cPrefForm + "_FILIAL" as character
	Local cCpoPrefixo := cPrefForm + "_TIPO" as character

	Default aHeader := {}
	Default aNoCopy := {}

	If ( Empty(aHeader) )
		aAdd( aHeader, cCpoFilial )
		aAdd( aHeader, cCpoPrefixo )
	EndIf

Return
/* 
	Função que valida se FIDC tem relacionamento com CLIENTES
*/
Static Function fVldInc(oModel)
	Local lRet := .T.
	Local cMsg	:= 'O Tipo de Solicitação '+M->Z10_TIPO+' não pode ser incluido pois ja existe.'
	Local cMsg1	:= 'Realizar a alteração / exclusão do tipo de solicitação já existente.'

	if oModel:GetOperation() == MODEL_OPERATION_INSERT

		dbselectarea("Z10")
		Z10->(dbSetOrder(1))
		If Z10->(dbSeek(FwXFilial("Z10") +M->Z10_TIPO+M->Z10_FDIC))
			Help(NIL ,NIL, 'Help',NIL, cMsg, 1, 0 , NIL, NIL, NIL, NIL, NIL, {cMsg1} )
			lret := .F.
		Endif

	endif

Return lRet
