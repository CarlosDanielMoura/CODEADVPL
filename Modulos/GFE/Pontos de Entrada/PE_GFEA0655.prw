
/*{Protheus.doc} GFEA0655
@description	Menu de Opções
@type   		User Function
@author			Ruann Carlos
@version   		1.00
@since     		30/06/2025
*/

user function GFEA0655()

	local _aDocFrete := PARAMIXB[1]
	local _aItensDoc := PARAMIXB[2]
	local _cOperPE   := PARAMIXB[3]
	local _aRet      := {}

	If AllTrim(GW1->GW1_CDTPDC) == "DTA"
		if Existblock("PPE31904")
			aAdd( _aRet , u_PPE31904( _aDocFrete , _aItensDoc , _cOperPE ) )
		else
			aAdd( _aRet , { _aDocFrete , _aItensDoc , _cOperPE } )
		endIf
	else
		If Existblock("PPE31800")
			_aRet := u_PPE31800()
		EndIf
	EndIf

return _aRet
