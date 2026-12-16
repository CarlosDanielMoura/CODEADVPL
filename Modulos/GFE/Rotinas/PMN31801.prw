#include "totvs.ch"
#include "protheus.ch"
#include "topconn.ch"
#include "FwMvcDef.ch"

/*/{Protheus.doc} PMN31801
Tela para parametrização de regras para Saida GFE.
@type user function
@author Carlos Daniel
@since 	04/09/2025	
@version 1.0.0
/*/
User Function PMN31801
	Local aArea   		:= GetArea()
	Private oBrowse 	:= FwLoadBrw("PMN31801")
	oBrowse:Activate()
	RestArea(aArea)
Return

/*
    Definição do Browse - Apresentação dos dados
*/
Static Function BrowseDef()
	Local oBrowse := FwMBrowse():New()

	oBrowse:SetAlias("Z19")
	oBrowse:SetDescription('Parametrização de Regras para Saída GFE')
	oBrowse:SetMenuDef("PMN31801")

Return oBrowse

/*
    Definio do Menu - Itens de menu
*/
Static Function MenuDef()

	Local aRotina := {}
	ADD OPTION aRotina Title 'Pesquisar' 					Action 'VIEWDEF.PMN31801' OPERATION 1 ACCESS 0
	ADD OPTION aRotina Title 'Visualizar' 				Action 'VIEWDEF.PMN31801' OPERATION 2 ACCESS 0
	ADD OPTION aRotina Title 'Incluir'    				Action 'VIEWDEF.PMN31801' OPERATION 3 ACCESS 0
	ADD OPTION aRotina Title 'Alterar'    				Action 'VIEWDEF.PMN31801' OPERATION 4 ACCESS 0
	ADD OPTION aRotina Title 'Excluir'    				Action 'VIEWDEF.PMN31801' OPERATION 5 ACCESS 0
	ADD OPTION aRotina Title 'Imprimir'   				Action 'VIEWDEF.PMN31801' OPERATION 8 ACCESS 0
	ADD OPTION aRotina Title 'Copiar'   					Action 'VIEWDEF.PMN31801' OPERATION 9 ACCESS 0
Return aRotina

/*
    Definio do Model - Regras de negcio e dados
*/
Static Function ModelDef()
	Local oModel 					:= Nil
	Local oStPai 					:= FWFormStruct(1, 'Z19')

	oModel	:= MPFormModel():New('PMN3180M')

	oModel:AddFields('Z19MASTER',Nil,oStPai)
	oModel:SetPrimaryKey({})
	oModel:SetDescription("Criação de Regras para Saida GFE")
Return oModel

/*
    Definio da View - Interface visual
*/
Static Function ViewDef()
	Local oModel
	Local oStrZ19
	Local oView
	oStrZ19   	:= FwFormStruct(2, 'Z19')
	oModel			:= FWLoadModel('PMN31801')
	oView       := FWFormView():New()


	oView:SetModel(oModel)
	oView:AddField("VIEW_Z19",oStrZ19, "Z19MASTER")
	oView:CreateHorizontalBox( 'TELA', 100 )
	oView:SetOwnerView("VIEW_Z19", "TELA")
Return oView
