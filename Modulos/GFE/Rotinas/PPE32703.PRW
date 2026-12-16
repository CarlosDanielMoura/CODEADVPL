#include "totvs.ch"
#include "protheus.ch"
#include "topconn.ch"

User Function PPE32703 ()
	Local lRet := .T.
	Local cProcessoGW1 := AllTrim( GW1->GW1_XPROC )
	Local nPosCampo    := 0
	Local nPos         := 0


	nPosCampo := aScan(AHEADDKD, {|aLinha| Upper(AllTrim(aLinha[2])) == "DKD_XCONTC"})


	If (FWIsInCallStack("GFEA065"))
		If ( nPosCampo > 0)
			for nPos := 1 to Len(ACOLSDKD)
				ACOLSDKD[nPos][nPosCampo] := cProcessoGW1
			next
		EndiF
	EndIf

Return lRet
