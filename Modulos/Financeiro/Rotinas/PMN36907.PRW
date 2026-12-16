#include "totvs.ch"
#include "fwmvcdef.ch"
#include "fweditpanel.ch"

/*/{Protheus.doc} PMN36907
Tela de Aprovação de Nota de Debito tabela SE1 com filtro no campo de banco=HPE
@type function
@author Crm Consultoria
@since 17/04/2025
@nested-tags: GAP 369
/*/ 
#define ROTINA_FILE             "PMN36907.prw"
#define VERSAO_ROTINA           "V" + Trim(AllToChar(GetAPOInfo(ROTINA_FILE)[04])) + "-" + Trim(AllToChar(GetAPOInfo(ROTINA_FILE)[05])) + "[" + Trim(AllToChar(GetAPOInfo(ROTINA_FILE)[03])) + "]"
#define ALIAS_FORM0             "SE1"
#define MODELO                  "PMN36907"
#define ID_MODEL                "PMN36907"
#define TITULO_MODEL            "Nota de Débito"
#define TITULO_VIEW             TITULO_MODEL
#define ID_MODEL_FORM0          ALIAS_FORM0 + "FORM0"
#define ID_VIEW_FORM0           "VIEW_FORM0"
#define PREFIXO_ALIAS_FORM0     Right(ALIAS_FORM0, 03)
#define TYPE_HEADER             1
#define TYPE_ITEMS              2

User Function PMN36907()
	Local oFwMBrowse    := Nil as object
	Local cAliasForm    := ALIAS_FORM0 as character
	Local cModel        := MODELO as character
	Local cTitle        := TITULO_MODEL as character
	Local bKeyCTRL_X    := {|| } as codeblock
	Local bFecharEdicao := {|| ( oView := FwViewActive(), IIF( Type("oView") == "O" , oView:ButtonCancelAction() , .F. ) ) } as codeblock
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

		bKeyCTRL_X := SetKey( K_CTRL_X, bFecharEdicao )

		oFwMBrowse:SetFilterDefault("E1_BCOCLI = 'HPE' .AND. E1_BAIXA='        '")

		oFwMBrowse:Activate()

		SetKey( K_CTRL_X, bKeyCTRL_X )
	Else
		MsgStop( "Atenção! Alias da Tabela " + cAliasForm + " não encontrado nesse grupo de empresa.", "HPE" )
	EndIf

Return lRet

/*
    Função que Monta o Menu da Rotina do Cadastro
*/
Static Function MenuDef()
	Local cModel   := MODELO as character
	Local aRotina  := {} as array

	ADD OPTION aRotina TITLE "Visualizar" ACTION "VIEWDEF." + cModel    OPERATION 2 ACCESS 0
	ADD OPTION aRotina TITLE "Aprovar"    ACTION "U_PMN36908()"	        OPERATION 9 ACCESS 0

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

	loadConfig( @aPrimaryKey, @aNoCopy )

	oStructForm := FWFormStruct( 1, cAliasForm )
	oModel      := MPFormModel():New( cIdModel, /*bPreValidacao*/, /*bPosValidacao*/, /*bCommit*/, /*bCancel*/ )

	//Carga por demanda devido performance
	oModel:SetOnDemand()

	oModel:AddFields( cIDModelForm, /*cOwner*/, oStructForm, /*bPreValidacao*/, /*bPosValidacao*/, /*bCarga*/ )

	oModel:SetPrimaryKey( aPrimaryKey )
	oModel:SetDescription( cTitle )
	oModel:GetModel(cIDModelForm):SetDescription( cTitle )
	oModel:GetModel(cIDModelForm):SetFldNoCopy( aNoCopy )

Return oModel

/*
    Função que Cria a Interface do Cadastro
*/
Static Function ViewDef()
	Local cModel       := MODELO as character
	Local cIDModelForm := ID_MODEL_FORM0 as character
	Local cIDViewForm  := ID_VIEW_FORM0 as character
	Local cAliasForm   := ALIAS_FORM0 as character
	Local nOperation   := 0 as numeric
	Local oModel       := Nil as object
	Local oStructForm  := Nil as object
	Local oView        := Nil as object

	oModel      := FWLoadModel( cModel )
	nOperation  := oModel:GetOperation()
	oStructForm := FWFormStruct( 2, cAliasForm )
	oView       := FWFormView():New()

	oView:SetModel( oModel )

	oView:AddField( cIDViewForm, oStructForm, cIDModelForm )

	oView:SetViewProperty( cIDViewForm, "SETLAYOUT", { FF_LAYOUT_VERT_DESCR_TOP, 5 } )

	oView:CreateHorizontalBox( "TOTAL", 100 )

	oView:SetOwnerView( cIDViewForm, "TOTAL" )

Return oView

/*
    Definição dos campos do cabeçalho, da linha única e do relacionamentos
*/
Static Function loadConfig(aHeader as array, aNoCopy as array)
	Local cPrefForm   := PREFIXO_ALIAS_FORM0 as character
	Local cCpoFilial  := cPrefForm + "_FILIAL" as character
	Local cCpoPrefixo := cPrefForm + "_PREFIXO" as character
	Local cCpoNum     := cPrefForm + "_NUM" as character
	Local cCpoParcela := cPrefForm + "_PARCELA" as character
	Local cCpoTipo    := cPrefForm + "_TIPO" as character

	Default aHeader := {}
	Default aNoCopy := {}

	If ( Empty(aHeader) )
		aAdd( aHeader, cCpoFilial )
		aAdd( aHeader, cCpoPrefixo )
		aAdd( aHeader, cCpoNum )
		aAdd( aHeader, cCpoParcela )
		aAdd( aHeader, cCpoTipo )
	EndIf

Return
