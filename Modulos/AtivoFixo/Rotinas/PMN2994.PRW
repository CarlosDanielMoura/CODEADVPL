#include 'totvs.ch'
#include 'FwMvcDef.ch'
#Include "TopConn.ch"

/**
 * PMN2994
 *
 * Cadastro de Area de Risco 
 *
 * @author Carlos Daniel
 * @since 11/07/2025
 * @version 1.0.0
 */
User Function PMN2994()
	Local oBrowse := FwLoadBrw("PMN2994")
	oBrowse:Activate()
Return


/*
    Definio do Browse - Apresentação dos dados
*/
Static Function BrowseDef()
	Local oBrowse := FwMBrowse():New()

	oBrowse:SetAlias("Z27")
	oBrowse:SetDescription("Cadastrar Area de Risco")
	oBrowse:SetMenuDef("PMN2994")

Return oBrowse

/*
    Definio do Menu - Itens de menu
*/
Static Function MenuDef()
	Local aMenu := {}
	ADD OPTION aMenu TITLE 'Visualizar'                                 ACTION 'VIEWDEF.PMN2994'        OPERATION 2         ACCESS 0
	ADD OPTION aMenu TITLE 'Incluir'                                    ACTION 'VIEWDEF.PMN2994'        OPERATION 3         ACCESS 0
	ADD OPTION aMenu TITLE 'Alterar'                                    ACTION 'VIEWDEF.PMN2994'        OPERATION 4         ACCESS 0
	ADD OPTION aMenu TITLE 'Excluir'                                    ACTION 'VIEWDEF.PMN2994'        OPERATION 5         ACCESS 0
	ADD OPTION aMenu TITLE 'Imprimir'                                   ACTION 'VIEWDEF.PMN2994'        OPERATION 8         ACCESS 0
Return aMenu

/*
    Definio do Model - Regras de negócio e dados
*/
Static Function ModelDef()
	Local oModel := MPFormModel():New("PMN2994M")
	Local oStructZ27 := FwFormStruct(1,"Z27")

	oModel:AddFields("Z27MASTER",Nil,oStructZ27)
	oModel:SetDescription("Cadastrar Area de Risco" )
	oModel:setPrimaryKey({})

	oStructZ27:SetProperty("Z27_COD"	, 		MODEL_FIELD_WHEN	, 	{|| lWhenAlter()}	)
	oStructZ27:SetProperty("Z27_COD"	, 		MODEL_FIELD_VALID	, 	{|| lValid()		} )
	oModel:SetVldActivate({|oModel| fPreVld(oModel)})
Return oModel

/*
    Definio da View - Interface visual
*/
Static Function ViewDef()
	Local oView := FwFormView():New()

	Local oStructZ27 := FwFormStruct(2,"Z27")
	Local oModel     := FwLoadModel("PMN2994")

	oView:SetModel(oModel)
	oView:AddField("VIEW_Z27",oStructZ27, "Z27MASTER")

	oView:CreateHorizontalBox("TELA" , 100)
	oView:SetOwnerView("VIEW_Z27", "TELA")
	oView:SetCloseOnOk({|| .T.})
Return oView


Static Function fPreVld(oModel)
	Local lRet := .T.
	Local lExiste := .F.
	Local nOpc := oModel:GetOperation()



	Local cQuerySN1 := ""

	cQuerySN1 += " SELECT COUNT(*) AS TOTAL " + CRLF
	cQuerySN1 += " FROM " + RetSqlName("SN1") + " " + CRLF
	cQuerySN1 += " WHERE N1_XAREARI = '" +  Z27_COD + "' "+  CRLF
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
	Local cArea 	:= oModel:GetValue("Z27MASTER","Z27_COD")
	Local lRet 		:= .T.
	Local lExiste := .F.

	Local cQueryZ27 := ""
	cQueryZ27 			+= " SELECT Z27_COD AS AREA " 						+ CRLF
	cQueryZ27 			+= " FROM " + RetSqlName("Z27") 	+ " " 	+ CRLF
	cQueryZ27 			+= " WHERE Z27_COD = '" +  cArea 	+ "' "	+ CRLF
	cQueryZ27 			+= "  AND D_E_L_E_T_ <> '*' "

	TCQuery cQueryZ27 New Alias "QRY_Z27"

	If !QRY_Z27->(EoF())
		If (UPPER(AllTrim(QRY_Z27->AREA)) == UPPER(AllTrim(cArea)))
			lExiste := .T.
		EndIf
	EndIf

	If (nOpc == MODEL_OPERATION_INSERT)
		If lExiste
			ExibeHelp("Help", "Área de Risco já cadastrada", "Área de Risco informada já está cadastrada no sistema.")
			lRet := .F.
		Else

		EndIf
	EndIf
	QRY_Z27->(DbCloseArea())
Return lRet








