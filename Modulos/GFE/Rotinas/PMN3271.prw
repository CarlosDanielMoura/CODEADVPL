#include "totvs.ch"
#include "protheus.ch"
#include "topconn.ch"
#include "FwMvcDef.ch"


/*/{Protheus.doc} PMN32701
	Tela para parametrização de regras para entradas GFE.
@type user function
@author Carlos Daniel
@since 	04/09/2025	
@version 1.0.0
/*/
User Function PMN3271
	Local aArea   		:= GetArea()
	Private oBrowse 	:= FwLoadBrw("PMN3271")
	oBrowse:Activate()
	RestArea(aArea)
Return

/*
    Definição do Browse - Apresentação dos dados
*/
Static Function BrowseDef()
	Local oBrowse := FwMBrowse():New()

	oBrowse:SetAlias("Z38")
	oBrowse:SetDescription('Parametrização de Regras para Entradas GFE')
	oBrowse:SetMenuDef("PMN3271")

Return oBrowse

/*
    Definio do Menu - Itens de menu
*/
Static Function MenuDef()

	Local aRotina := {}
	ADD OPTION aRotina Title 'Pesquisar' 					Action 'VIEWDEF.PMN3271' 					OPERATION 1 ACCESS 0
	ADD OPTION aRotina Title 'Visualizar' 				Action 'VIEWDEF.PMN3271' 					OPERATION 2 ACCESS 0
	ADD OPTION aRotina Title 'Incluir'    				Action 'VIEWDEF.PMN3271' 					OPERATION 3 ACCESS 0
	ADD OPTION aRotina Title 'Alterar'    				Action 'VIEWDEF.PMN3271' 					OPERATION 4 ACCESS 0
	ADD OPTION aRotina Title 'Excluir'    				Action 'VIEWDEF.PMN3271' 					OPERATION 5 ACCESS 0
	ADD OPTION aRotina Title 'Imprimir'   				Action 'VIEWDEF.PMN3271' 					OPERATION 8 ACCESS 0
	ADD OPTION aRotina Title 'Copiar'   					Action 'VIEWDEF.PMN3271' 					OPERATION 9 ACCESS 0
Return aRotina

/*
    Definio do Model - Regras de negcio e dados
*/
Static Function ModelDef()
	Local oModel 					:= Nil
	Local oStPai 					:= FWFormStruct(1, 'Z38')

	oModel	:= MPFormModel():New('PMN3271M', ,, )

	oModel:AddFields('Z38MASTER',Nil,oStPai)
	oModel:SetPrimaryKey({})
	oModel:SetDescription("Criação de Regras para ENTRADAS GFE")
Return oModel

/*
    Definio da View - Interface visual
*/
Static Function ViewDef()
	Local oModel
	Local oStrZ38
	Local oView
	oStrZ38   	:= FwFormStruct(2, 'Z38')
	oModel			:= FWLoadModel('PMN3271')
	oView       := FWFormView():New()


	oView:SetModel(oModel)
	oView:AddField("VIEW_Z38",oStrZ38, "Z38MASTER")
	oView:CreateHorizontalBox( 'TELA', 100 )
	oView:SetOwnerView("VIEW_Z38", "TELA")
Return oView
