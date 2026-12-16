#include 'totvs.ch'
#include 'FwMvcDef.ch'
#Include "TopConn.ch"

/**
 * PMN2991
 *
 * Cadastro de cores de Veiculos
 *
 * @author Carlos Daniel
 * @since 11/07/2025
 * @version 1.0.0
 */
User Function PMN2991()
	Local oBrowse := FwLoadBrw("PMN2991")
	oBrowse:Activate()
Return


/*
    Definio do Browse - Apresentação dos dados
*/
Static Function BrowseDef()
	Local oBrowse := FwMBrowse():New()

	oBrowse:SetAlias("Z24")
	oBrowse:SetDescription("Cadastro de Cores")
	oBrowse:SetMenuDef("PMN2991")

Return oBrowse

/*
    Definio do Menu - Itens de menu
*/
Static Function MenuDef()
	Local aMenu := {}
	ADD OPTION aMenu TITLE 'Visualizar'                                 ACTION 'VIEWDEF.PMN2991'        OPERATION 2         ACCESS 0
	ADD OPTION aMenu TITLE 'Incluir'                                    ACTION 'VIEWDEF.PMN2991'        OPERATION 3         ACCESS 0
	ADD OPTION aMenu TITLE 'Alterar'                                    ACTION 'VIEWDEF.PMN2991'        OPERATION 4         ACCESS 0
	ADD OPTION aMenu TITLE 'Excluir'                                    ACTION 'VIEWDEF.PMN2991'        OPERATION 5         ACCESS 0
	ADD OPTION aMenu TITLE 'Imprimir'                                   ACTION 'VIEWDEF.PMN2991'        OPERATION 8         ACCESS 0
Return aMenu

/*
    Definio do Model - Regras de negócio e dados
*/
Static Function ModelDef()
	Local oModel := MPFormModel():New("PMN2991M")
	Local oStructZ24 := FwFormStruct(1,"Z24")

	oModel:AddFields("Z24MASTER",Nil,oStructZ24)
	oModel:SetDescription("Cadastro de Cores" )
	oModel:setPrimaryKey({})

	oStructZ24:SetProperty("Z24_COD"	, 		MODEL_FIELD_WHEN	, 	{|| lWhenAlter()}	)
	oStructZ24:SetProperty("Z24_COD"	, 		MODEL_FIELD_VALID	, 	{|| lValid()		} )
	oModel:SetVldActivate({|oModel| fPreVld(oModel)})
Return oModel

/*
    Definio da View - Interface visual
*/
Static Function ViewDef()
	Local oView := FwFormView():New()

	Local oStructZ24 := FwFormStruct(2,"Z24")
	Local oModel     := FwLoadModel("PMN2991")

	oView:SetModel(oModel)
	oView:AddField("VIEW_Z24",oStructZ24, "Z24MASTER")

	oView:CreateHorizontalBox("TELA" , 100)
	oView:SetOwnerView("VIEW_Z24", "TELA")

	oView:SetCloseOnOk({|| .T.})
Return oView


Static Function fPreVld(oModel)
	Local lRet := .T.
	Local lExiste := .F.
	Local nOpc := oModel:GetOperation()



	Local cQuerySN1 := ""

	cQuerySN1 += " SELECT COUNT(*) AS TOTAL " + CRLF
	cQuerySN1 += " FROM " + RetSqlName("SN1") + " " + CRLF
	cQuerySN1 += " WHERE N1_COR = '" +  Z24_COD + "' "+  CRLF
	cQuerySN1 += "   AND D_E_L_E_T_ <> '*' "

	TCQuery cQuerySN1 New Alias "QRY_SN1"

	If !QRY_SN1->(EoF())
		If (QRY_SN1->TOTAL > 0)
			lExiste := .T.
		EndIf
	EndIf

	If (nOpc == MODEL_OPERATION_DELETE)
		If lExiste
			ExibeHelp("Help", "Não é possivel excluir cor que ja está cadastrada no item do Ativo Fixo", "Para realizar a exclusão desvincule a cor do item do Ativo Fixo.")
			lRet := .F.
		EndIf
	EndIf

	QRY_SN1->(DbCloseArea())

Return lRet



Static Function lWhenAlter()
	Local oModel    := FWModelActive()
	Local lRet 			:= .T.
	Local nOpc 			:= oModel:GetOperation()


	If(nOpc == MODEL_OPERATION_UPDATE)
		lRet := .F.
	EndIf
Return lRet


Static Function lValid()
	Local oModel  := FWModelActive()
	Local nOpc 		:= oModel:GetOperation()
	Local cCor 		:= oModel:GetValue("Z24MASTER","Z24_COD")
	Local lRet 		:= .T.
	Local lExiste := .F.

	Local cQueryZ24 := ""
	cQueryZ24 			+= " SELECT Z24_COD AS COR " + CRLF
	cQueryZ24 			+= " FROM " + RetSqlName("Z24") + " " + CRLF
	cQueryZ24 			+= " WHERE Z24_COD = '" +  cCor + "' "+  CRLF
	cQueryZ24 			+= "  AND D_E_L_E_T_ <> '*' "

	TCQuery cQueryZ24 New Alias "QRY_Z24"

	If !QRY_Z24->(EoF())
		If (UPPER(AllTrim(QRY_Z24->COR)) == UPPER(AllTrim(cCor)))
			lExiste := .T.
		EndIf
	EndIf

	If (nOpc == MODEL_OPERATION_INSERT)
		If lExiste
			ExibeHelp("Help", "Cor já cadastrada", "A Cor informada já está cadastrada no sistema.")
			lRet := .F.
		Else

		EndIf
	EndIf
	QRY_Z24->(DbCloseArea())
Return lRet





