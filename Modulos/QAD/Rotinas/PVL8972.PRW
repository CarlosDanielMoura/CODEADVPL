#include "totvs.ch"
#include "protheus.ch"
#include "topconn.ch"


/*/{Protheus.doc} PVL8971
 Geração de código inteligente com sequência e ano atual para auditoria
 Formato final: PREFIXO-SEQUÊNCIA/ANO (ex: SGQ-IN-001/2025)
@author Carlos
@since 18/07/2025
@version 1.3.0
/*/
User Function PVL8972()
	Local aArea    := FWGetArea()
	Local lWhen    := .T.
	IF (ALTERA)
		lWhen := .F.
	EndIf
	FWRestArea(aArea)
Return lWhen
