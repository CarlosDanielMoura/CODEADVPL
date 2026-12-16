
#include "totvs.ch"
#include "protheus.ch"
#include "topconn.ch"
#include "FwMvcDef.ch"

/*/{Protheus.doc} PMN10051
Rotina para ver as integrações de Complementos de Notas Fiscais (Desepesa de importação).
@type user function
@author Carlos Daniel
@since 26/01/2026
@version 1.0.0
/*/
User Function PMN10051
	Local aArea   		:= GetArea()
	Private oBrowse 	:= FwLoadBrw("PMN10051")
	oBrowse:Activate()
	RestArea(aArea)
Return

/*
    Definio do Browse - Apresentação dos dados
*/
Static Function BrowseDef()
	Local oBrowse := FwMBrowse():New()

	oBrowse:SetAlias("Z46")
	oBrowse:SetDescription('Painel de Integração Despesa de importação')
	oBrowse:SetMenuDef("PMN10051")

Return oBrowse

/*
    Definio do Menu - Itens de menu
*/
Static Function MenuDef()

	Local aRotina := {}
	ADD OPTION aRotina Title 'Pesquisar' 					Action 'VIEWDEF.PMN10051' OPERATION 1 ACCESS 0
	ADD OPTION aRotina Title 'Visualizar' 				Action 'VIEWDEF.PMN10051' OPERATION 2 ACCESS 0
	ADD OPTION aRotina Title 'Alterar'    				Action 'VIEWDEF.PMN10051' OPERATION 4 ACCESS 0
	ADD OPTION aRotina Title 'Alterar TES'       	Action 'U_PMN10052()'     OPERATION 9 ACCESS 0
	ADD OPTION aRotina Title 'Alterar Serie'     	Action 'U_PMN10053()'     OPERATION 10 ACCESS 0
Return aRotina

/*
    Definio do Model - Regras de negocio e dados
*/
Static Function ModelDef()
	Local oModel 					:= Nil
	Local oStPai 					:= FWFormStruct(1, 'Z46')

	oModel	:= MPFormModel():New('PMN1005M')

	oModel:AddFields('Z46MASTER',Nil,oStPai)
	oModel:SetPrimaryKey({})
	oModel:SetDescription("Painel de Integração Despesa de importação")
Return oModel

/*
    Definio da View - Interface visual
*/
Static Function ViewDef()
	Local oModel
	Local oStrZ19
	Local oView
	oStrZ19   	:= FwFormStruct(2, 'Z46')
	oModel			:= FWLoadModel('PMN10051')
	oView       := FWFormView():New()


	oView:SetModel(oModel)
	oView:AddField("VIEW_Z46",oStrZ19, "Z46MASTER")
	oView:CreateHorizontalBox( 'TELA', 100 )
	oView:SetOwnerView("VIEW_Z46", "TELA")
Return oView

