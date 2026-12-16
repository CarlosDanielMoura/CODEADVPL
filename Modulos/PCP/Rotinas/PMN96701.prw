#include "totvs.ch"
#include "protheus.ch"
#include "topconn.ch"
#include "FwMvcDef.ch"


/*/{Protheus.doc} PMN96701
 Rotina para geração de Etiqueta para-brisa
@type user function
@author Carlos Daniel
@since 17/04/2025
@version 1.0.0
/*/
User Function PMN96701()
	Local aArea   		:= GetArea()
	Private oBrowse 	:= FWmBrowse():New()
	Private aRotina 	:= MenuDef()


	oBrowse:SetAlias( 'Z45' )
	oBrowse:SetDescription('Etiqueta Para-brisa')
	oBrowse:Activate()

	RestArea(aArea)
Return

/*
    Definição do Menu - Itens de menu
*/
Static Function MenuDef()

	Local aRotina := {}
	ADD OPTION aRotina Title 'Incluir' 					  Action 'VIEWDEF.PMN96701' 					OPERATION 3 ACCESS 0
	ADD OPTION aRotina Title 'Pesquisar' 					Action 'VIEWDEF.PMN96701' 					OPERATION 1 ACCESS 0
	ADD OPTION aRotina Title 'Visualizar' 				Action 'VIEWDEF.PMN96701' 					OPERATION 2 ACCESS 0
	ADD OPTION aRotina Title 'Imprimir'   				Action 'VIEWDEF.PMN96701' 					OPERATION 8 ACCESS 0
	ADD OPTION aRotina Title 'Gerar Etiqueta'     Action 'u_PMN96702()' 					    OPERATION 9 ACCESS 0
Return aRotina

/*
    Definição do Model - Regras de negócio e dados
*/
Static Function ModelDef()
	Local oModel 					:= Nil
	Local oStPai 					:= FWFormStruct(1, 'Z45')
	oModel	:= MPFormModel():New('PMN967M', ,, )
	oModel:AddFields('Z45MASTER',,oStPai)
	oModel:SetPrimaryKey({})
	oModel:SetDescription("Etiqueta Para-brisa")
	oModel:GetModel( 'Z45MASTER' ):SetDescription( 'Dados Principais para gerar Etiqueta' )

Return oModel

/*
    Definição da View - Interface visual
*/
Static Function ViewDef()
	Local oModel
	Local oStrZ45
	Local oView

	oStrZ45   	:= FwFormStruct(2, 'Z45')

	oModel			:= FWLoadModel('PMN96701')

	oView       := FWFormView():New()
	oView:SetModel(oModel)
	oView:AddField('Z45MASTER', 	oStrZ45, 	'Z45MASTER'	)
	oView:CreateHorizontalBox( 'CABEC', 100 )
	oView:SetOwnerView( 'Z45MASTER'	, 'CABEC' 	)
	oView:EnableTitleView('Z45MASTER','Etiqueta Para-brisa' )
Return oView




