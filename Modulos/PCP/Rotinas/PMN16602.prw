#include "totvs.ch"
#include "protheus.ch"
#include "topconn.ch"

/*/{Protheus.doc} PMN16602T
	Funo que vai criar a tela de impresso do livreto de bordo.
	@type user function
	@author Carlos Daniel
	@since 07/04/2025
	@version 1.0.0
/*/
User Function PMN16602T
	Local aArea         := FWGetArea()
	Local nCorFundo     := RGB(255, 255, 255)
	Local nJanAltura    := 250
	Local nJanLargur    := 800
	Local cJanTitulo    := 'Impresso de Etiqueta Livreto de Bordo'
	Local lDimPixels    := .T.
	Local lCentraliz    := .T.
	Local nObjLinha     := 0
	Local nObjColun     := 0
	Local nObjLargu     := 0
	Local nObjAltur     := 0

	Private cFontNome   := 'Tahoma'
	Private oFontPadrao := TFont():New(cFontNome, , -12)
	Private oDialogPvt
	Private bBlocoIni   := {}
	Private oGetObj0
	Private xGetObj0    := Space(12)
	Private oSayObj1
	Private cSayObj1    := 'Ord. Produto: '
	Private oSayObj3
	Private cSayObj3    := 'Descrio Veiculo: '
	Private oSayObj6
	Private cSayObj6   	:= 'Chassi: '
	Private oSayObj7
	Private cSayObj7   	:= 'Nro Motor: '
	Private oGetObj2
	Private xGetObj2    := Space(14)
	Private oGetObj4
	Private xGetObj4    := Space(60)
	Private oGetObj6
	Private xGetObj6    := Space(25)
	Private oGetObj7
	Private xGetObj7    := Space(21)

	oDialogPvt := TDialog():New(0, 0, nJanAltura, nJanLargur, cJanTitulo, , , , , , nCorFundo, , , lDimPixels)

	nObjLinha := 25
	nObjColun := 160
	nObjLargu := 100
	nObjAltur := 10
	oGetObj0  := TGet():New(nObjLinha, nObjColun, {|u| Iif(PCount() > 0 , xGetObj0 := u, xGetObj0)}, oDialogPvt, nObjLargu, nObjAltur,,,,, oFontPadrao, , , lDimPixels)
	oGetObj0:bValid := {|| ;
		PMN16602VAL(), ;
		oGetObj4:Refresh(), ;
		oGetObj6:Refresh(), ;
		oGetObj7:Refresh(), ;
		Sleep(500), ;
		IIF(!Empty(xGetObj4) .AND. !Empty(xGetObj6) .AND. !Empty(xGetObj7), ;
		PMN16602ET(ALLTRIM(xGetObj0), ALLTRIM(xGetObj4), ALLTRIM(xGetObj6), ALLTRIM(xGetObj7)), ;
		fwAlertWarning("Dados incompletos para imprimir!", "Aviso")), ;
		.T. ;
		}

	nObjLinha := 27
	nObjColun := 115
	nObjLargu := 60
	nObjAltur := 10
	oSayObj1  := TSay():New(nObjLinha, nObjColun, {|| cSayObj1}, oDialogPvt,, oFontPadrao, , , , lDimPixels,,, nObjLargu, nObjAltur, , , , , ,)

	nObjLinha := 57
	nObjColun := 15
	nObjLargu := 45
	nObjAltur := 100
	oSayObj7  := TSay():New(nObjLinha, nObjColun, {|| cSayObj7}, oDialogPvt,, oFontPadrao, , , , lDimPixels,,, nObjLargu, nObjAltur, , , , , ,)

	nObjLinha := 55
	nObjColun := 60
	nObjLargu := 100
	nObjAltur := 10
	oGetObj7 := TGet():New(nObjLinha, nObjColun, {|u| Iif(PCount() > 0 , xGetObj7 := u, xGetObj7)}, oDialogPvt, nObjLargu, nObjAltur,,,,, oFontPadrao, , , lDimPixels)

	nObjLinha := 600
	nObjColun := 900
	nObjLargu := 1
	nObjAltur := 1
	oGetObj2  := TGet():New(nObjLinha, nObjColun, {|u| Iif(PCount() > 0 , xGetObj2 := u, xGetObj2)}, oDialogPvt, nObjLargu, nObjAltur,,,,, oFontPadrao, , , lDimPixels)
	oGetObj2:bGotFocus:={|| oGetObj0:SetFocus()}

	nObjLinha := 57
	nObjColun := 190
	nObjLargu := 55
	nObjAltur := 10
	oSayObj3  := TSay():New(nObjLinha, nObjColun, {|| cSayObj3}, oDialogPvt,, oFontPadrao, , , , lDimPixels,,, nObjLargu, nObjAltur, , , , , ,)

	nObjLinha := 55
	nObjColun := 250
	nObjLargu := 130
	nObjAltur := 10
	oGetObj4  := TGet():New(nObjLinha, nObjColun, {|u| Iif(PCount() > 0 , xGetObj4 := u, xGetObj4)}, oDialogPvt, nObjLargu, nObjAltur,, , , , oFontPadrao, , , lDimPixels)

	nObjLinha := 87
	nObjColun := 130
	nObjLargu := 60
	nObjAltur := 10
	oSayObj6  := TSay():New(nObjLinha, nObjColun, {|| cSayObj6}, oDialogPvt,, oFontPadrao, , , , lDimPixels, , , nObjLargu, nObjAltur, , , , , ,)

	nObjLinha := 85
	nObjColun := 160
	nObjLargu := 100
	nObjAltur := 10
	oGetObj6 := TGet():New(nObjLinha, nObjColun, {|u| Iif(PCount() > 0 , xGetObj6 := u, xGetObj6)}, oDialogPvt, nObjLargu, nObjAltur,, ,,, oFontPadrao, , , lDimPixels)
	oDialogPvt:Activate(,,,lCentraliz,{||/*valida Saida*/},,{|| /*Valida abertura da tela*/})
	FWRestArea(aArea)
Return

/*
	Funo que vai validar a ordem de produo e preencher os campos da tela com os dados do produto
*/
Static Function PMN16602VAL()
	Local lRet := .T.

	DbSelectArea("P30")
	P30->(dbSetOrder(3))
	If P30->(MsSeek(FwxFilial("P30") + AvKey(xGetObj0, "P30_XOP")))
		xGetObj7 := P30->P30_XNRMOT
		xGetObj4 := P30->P30_XDESC
		xGetObj6 := P30->P30_XCHASSI
	EndIf

Return lRet

/*
	Funo que vai Imprimir as etiquetas do livreto de bordo
*/
Static Function PMN16602ET(cCodPrd, cDesc, cChassi, cNroMotor)

	If( !Empty(cCodPrd) .AND. !Empty(cDesc) .AND. !Empty(cChassi) )

		If ( P30->(MsSeek(FwxFilial("P30") + AvKey(xGetObj0, "P30_XOP"))) )
			MsgRun("Imprimindo Etiqueta do livreto de Bordo", "Imprimindo",{|| PMN16602IMP(cDesc,cChassi,cNroMotor)})
			IF !(P30->P30_XFLIMP == "S")
				RecLock('P30', .F.)
				P30->P30_XFLIMP := "S"
				P30->P30_XDTIMP := Date()
				P30->(MsUnlock())
			EndIf
			P30->(DbCloseArea())
			xGetObj7 := " "
			xGetObj4 := " "
			xGetObj6 := " "
		EndIf

	Else
		fwAlertWarining("Não foi possivel imprimir a etiqueta falta de dados", 'Atenção')
		P30->(DbCloseArea())
	EndIf

Return

/*/
	Função de conexão com a impressora ZEBRA para impressão de etiquetas
/*/
Static Function PMN16602IMP(cDesc,cChassi,cNroMotor)
	Local cPorta 			:= "LPT1"
	Local cModelo 			:= "ZEBRA"
	Local nQtdCopias 		:= 2
	LOCAL cZPL 				:= ''

	cZPL := ;
		'CT~~CD,~CC^~CT~' 																			+ CRLF + ;
		'^XA~TA000~JSN^LT0^MNW^MTT^PON^PMN^LH0,0^JMA^PR2,2~SD30^JUS^LRN^CI0^XZ' 					+ CRLF + ;
		'^XA' 																						+ CRLF + ;
		'^MMT' 																						+ CRLF + ;
		'^PW799' 																					+ CRLF + ;
		'^LL0400' 																					+ CRLF + ;
		'^LS0' 																						+ CRLF + ;
		'^FT82,44^A0N,23,24^FH\^FD' 		+ ALLTRIM(cDesc) 			+ '^FS' 					+ CRLF + ;
		'^FT196,88^A0N,28,45^FH\^FD' 		+ ALLTRIM(cChassi) 			+ '^FS' 					+ CRLF + ;
		'^FT472,44^A0N,23,24^FH\^FD' 		+ ALLTRIM(cNroMotor) 		+ '^FS' 					+ CRLF + ;
		'^PQ' 								+ LTRIM(STR(nQtdCopias)) 	+ ',0,1,Y^XZ' 				+ CRLF

	MSCBPRINTER(cModelo, cPorta, , 10, .F.,,,,,,.F.,)
	MSCBChkStatus(.F.)
	MSCBBegin(nQtdCopias, 6, 100)
	MSCBSAY(11, 12, cZPL, "N", "A", "015,008")
	MSCBEnd()
	MSCBClosePrinter()

Return


