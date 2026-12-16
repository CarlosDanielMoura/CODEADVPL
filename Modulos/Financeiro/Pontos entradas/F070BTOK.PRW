#include "protheus.ch"
#include "totvs.ch"

/*/{Protheus.doc} F070BTOK
O ponto de entrada F070BTOK será habilitado na confirmação da baixa a receber.
Esse RdMake efetua validações com relação a baixa a receber, retorna .T. para aprovar a baixa ou .F. para reprovar e voltar para a tela com o titulo que será baixado.
Não devem se alterar os valores das variaveis PRIVATE pois os valores da baixa nao serao recalculados nesse momento.
.T. - para aprovar a baixa - .F. - para reprovar e voltar para a tela com o título a ser baixado.
@type function
@author Carlos Daniel
@since 17/12/2025
@version 1.0.0
@see https://tdn.totvs.com/pages/releaseview.action?pageId=6070915
/*/
User Function F070BTOK()
	Local lRet := .T.
	If (CMOTBX == 'DEB CONCES')
		If EXISTBLOCK("PPE75601")
			lRet := EXECBLOCK("PPE75601")
		EndIf
	EndIf

	// HD727995 - Paula Denise (pc809001) - 13/11/2026 - SN
	If (CMOTBX == 'DEVOLUCAO')
		If EXISTBLOCK("PPE75604")
			lRet := EXECBLOCK("PPE75604")
		EndIf
	EndIf
	// HD727995 - Paula Denise (pc809001) - 13/11/2026 - EN

Return (lRet)
