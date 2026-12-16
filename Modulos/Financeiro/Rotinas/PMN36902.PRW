
#Include 'Protheus.ch'
#Include 'FWMVCDef.ch'

Static cTitulo := "Parceria x Bancos"
/*/{Protheus.doc} PMN36902
Tela  de cadastro de Parceria x Bancos
@type function
@version 1.0 
@author CRM Consultoria
@since 09/04/2025
/*/
User Function PMN36902()

	Local aArea   := GetArea()
	Local oBrowse
	Private aRot := MenuDef()

	oBrowse := FWMBrowse():New()
	oBrowse:SetAlias("Z03")
	oBrowse:SetDescription(cTitulo)
	oBrowse:Activate()

	RestArea(aArea)

Return

//Criação do menu MVC
Static Function MenuDef()
	Local aRot	:= {}

	ADD OPTION aRot TITLE "Pesquisar" 	ACTION "PesqBrw"			OPERATION 0							ACCESS 0 //"Pesquisar"
	ADD OPTION aRot TITLE "Visualizar"	ACTION "VIEWDEF.PMN36902"	OPERATION MODEL_OPERATION_VIEW		ACCESS 0 //"Visualizar"
	ADD OPTION aRot TITLE "Incluir" 	ACTION "VIEWDEF.PMN36902"	OPERATION MODEL_OPERATION_INSERT	ACCESS 0 //"Incluir"
	ADD OPTION aRot TITLE "Alterar" 	ACTION "VIEWDEF.PMN36902"	OPERATION MODEL_OPERATION_UPDATE	ACCESS 0 //"Alterar"
	ADD OPTION aRot TITLE "Excluir" 	ACTION "VIEWDEF.PMN36902"	OPERATION MODEL_OPERATION_DELETE	ACCESS 3 //"Excluir"

Return aRot

//Criação do modelo de dados MVC 
Static Function ModelDef()
	Local oStruZ03 		:= FWFormStruct(1,'Z03')
	Local oStruZ04 		:= NIL
	Local oModel 		:= NIL
	Local aGatilhos 	:= {}

	oStruZ04 := FWFormStruct(1,'Z04')

	aAdd(aGatilhos, FWStruTriggger( "Z03_NUMCON","Z03_DESCRI","U_PMN3694A(M->Z03_BANCO,M->Z03_AGENC,M->Z03_NUMCON)",.F.,"",0,'',NIL,"01"))
	oStruZ03:AddTrigger(aGatilhos[1][01],aGatilhos[1][02],aGatilhos[1][03],aGatilhos[1][04])

	oModel := MPFormModel():New('PPM3692M',{|oModel| PMN36902P(oModel:GetOperation(), oModel)},{|oModel| PMN36902B(oModel:GetOperation(), oModel)},{|oModel|PMN36902CO(oModel)})
	oModel:AddFields('Z03MASTER',,oStruZ03)
	oModel:GetModel('Z03MASTER'):SetDescription("Cadastro de Parceria x Banco")
	oModel:SetPrimaryKey({"Z03_CODIGO"})

	oModel:AddGrid("Z04VEIC",'Z03MASTER',oStruZ04)
	oModel:GetModel("Z04VEIC"):SetOptional(.T.)
	oModel:SetRelation( 'Z04VEIC', {{'Z04_FILIAL','xFilial("Z04")'},{'Z04_TPAUTO',"'1'"},{'Z04_CODIGO','Z03_CODIGO'}} )
	oModel:GetModel('Z04VEIC'):SetDescription("Veículos")

	oModel:AddGrid('Z04PECAS','Z03MASTER',oStruZ04)
	oModel:GetModel("Z04PECAS"):SetOptional(.T.)
	oModel:SetRelation( 'Z04PECAS', {{'Z04_FILIAL','xFilial("Z04")'},{'Z04_TPAUTO',"'2'"},{'Z04_CODIGO','Z03_CODIGO'}} )
	oModel:GetModel('Z04PECAS'):SetDescription("Peças")

Return oModel

//Criação da visão MVC
Static Function ViewDef()
	Local oModel 		:= FWLoadModel('PMN36902')
	Local oStruZ03 		:= FWFormStruct(2, 'Z03')
	Local oStruZ04u		:= NIL
	Local oStruZ04p		:= NIL
	Local oView 		:= FWFormView():New()


	oStruZ04u := FWFormStruct(2,'Z04',{|cCampo| AllTrim(cCampo) $ 'Z04_PERCIN|Z04_PERFIN|Z04_PARVEI|Z04_CLASSI|Z04_PERCEN'})
	oStruZ04p := FWFormStruct(2,'Z04',{|cCampo| AllTrim(cCampo) $ 'Z04_PERCIN|Z04_PERFIN|Z04_PARPEC|Z04_CLASSI|Z04_PERCEN'})

	oView:SetModel(oModel)

	oView:CreateVerticalBos("TESTE",100)

	oView:CreateHorizontalBox("MAIN",30,"TESTE")
	oView:CreateHorizontalBox("ITEMS",70,"TESTE")

	oView:AddField('VIEW_Z03',oStruZ03,'Z03MASTER')
	oView:SetOwnerView('VIEW_Z03','MAIN')
	oView:CreateFolder('PASTAS',"ITEMS")

	oView:AddGrid ('VIEW_USU', oStruZ04u, 'Z04VEIC')
	oView:AddSheet( 'PASTAS', 'ABA01', "Veículos" )
	oView:CreateHorizontalBox( 'ESQUERDA' , 100,,, 'PASTAS', 'ABA01' )
	oView:SetOwnerView( 'Z04VEIC' , 'ESQUERDA')

	oView:AddGrid ('VIEW_PRO', oStruZ04p, 'Z04PECAS')
	oView:AddSheet( 'PASTAS', 'ABA02', "Peças" )
	oView:CreateHorizontalBox( 'DIREITA' , 100,,, 'PASTAS', 'ABA02' )
	oView:SetOwnerView( 'Z04PECAS' , 'DIREITA')

Return oView

//Rotina auxiliar para validar a tela de cadastro. Modelpos
Static Function PMN36902B(nOpc, oModel)
	Local lRet := .T.

Return lRet

//Rotina auxiliar para validar a tela de cadastro. Modelpre
Static Function PMN36902P(nOpc, oModel)
	Local lRet := .T.

Return lRet

//Rotina que faz Comitt do formulario
Static Function PMN36902CO(oModel)
	Local lRet		:= .T.

	lRet := FWFormCommit(oModel)

Return lRet
