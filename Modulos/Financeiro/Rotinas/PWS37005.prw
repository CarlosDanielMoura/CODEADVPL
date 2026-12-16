#INCLUDE 'Protheus.ch'
#INCLUDE 'Restful.ch'

/*/ {Protheus.doc} WSCONEXAO
Classe para consumo de APIs de sistemas terceiros - HPE
@type Class
@author Jair Matos
@since 30/04/2025
/*/
Class WSCONEXAO

	Data cUrlBase
	Data cKey
	Data cAuth
	Data aHeader
	Data cEndPoint

	Method New() Constructor
	Method PostCarta()
	Method GetCarta()
	Method GetHeader()

EndClass
/*/ {Protheus.doc} New
Construtor de classe
@type Method
@author Jair Matos
@since 21/01/2025
/*/
Method New() Class WSCONEXAO

	self:cUrlBase   := SUPERGETMV("HP_URLEXT")// url padrao de acesso as APIS da HPE
	self:cKey       := SUPERGETMV("MV_XKEYHPE")// chave de acesso do HPE
	self:cAuth      := SUPERGETMV("MV_XAUTHPE")// autenticação do HPE
	self:aHeader    := self:GetHeader()

Return self

/*/ {Protheus.doc} GetCarta
	Metodo da API para retornar as cartas pendentes no HPE
	@type Method
	@author Jair Matos
	@since 21/01/2025
/*/
Method GetCarta() Class WSCONEXAO

	Local aJson     := {}
	Local oRest     := FwRest():New( self:cUrlBase ) // Instancia a classe FwRest já setando a URL base
	Local oJsonRet  := JsonObject():New()
	Local oJsonBody := JsonObject():New()

	// Define o EndPoint a ser utilizado
	self:cEndPoint := '/carta'
	oRest:SetPath( self:cEndPoint )

	//Montagem do Json, que será convertido em texto após chamada do método ToJson()

	// Adicionando array de endereços
	aJson := {}

	aadd(aJson,JsonObject():new())

	aJson[1]['nome-remetente'] := "CON ELEVACAO"
	aJson[1]['nome-destinatario'] := "BR SUPPLY"
	aJson[1]['key'] := self:cKey
	aJson[1]['auth'] := self:cAuth
	aJson[1]['modo'] := "CONSULTA"
	oJsonBody["arquivo"] := aJson

	// Define o Body da requisição
	oRest:SetPostParams( oJsonBody:ToJson() )

	// Realiza a chamada GET passando o token de autenticação no Header
	If oRest:Post(self:aHeader)
		// Sucesso
		oJsonRet:FromJson( oRest:GetResult() )
	Else
		// Falha
		oJsonRet:FromJson( oRest:GetLastError() )
	EndIf

Return oJsonRet
/*/ {Protheus.doc} PostCarta
	Grava Carta Resgate na Extranet
	@type Method
	@author Jair Matos
	@since 21/01/2025
/*/
Method PostCarta(cNumPedBR) Class WSCONEXAO

	Local aJson     := {}
	Local oRest     := FwRest():New( self:cUrlBase ) // Instancia a classe FwRest já setando a URL base
	Local oJsonRet  := JsonObject():New()
	Local oJsonBody := JsonObject():New()

	// Define o EndPoint a ser utilizado
	self:cEndPoint := '/carta'
	oRest:SetPath( self:cEndPoint )

	//Montagem do Json, que será convertido em texto após chamada do método ToJson()

	// Adicionando array de endereços
	aJson := {}

	aadd(aJson,JsonObject():new())

	aJson[1]['nome-remetente'] := "CON ELEVACAO"
	aJson[1]['nome-destinatario'] := "BR SUPPLY"
	aJson[1]['key'] := self:cKey
	aJson[1]['auth'] := self:cAuth
	aJson[1]['carta'] := Val(cNumPedBR)
	oJsonBody["arquivo"] := aJson

	// Define o Body da requisição
	oRest:SetPostParams( oJsonBody:ToJson() )

	// Realiza a chamada GET passando o token de autenticação no Header
	If oRest:Post(self:aHeader)
		// Sucesso
		oJsonRet:FromJson( oRest:GetResult() )
	Else
		// Falha
		oJsonRet:FromJson( oRest:GetLastError() )
	EndIf

Return oJsonRet
/*/ {Protheus.doc} GetHeader
	Retorna o cabeçalho padrão para as requisições
	@type Method
	@author Leonardo Bilar
	@since 21/05/2024
/*/
Method GetHeader() Class ConAPI

	Local aHeader   := {}

	Aadd( aHeader, "Content-Type: application/json" )

Return aHeader
