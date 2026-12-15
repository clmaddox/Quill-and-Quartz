(:test)
function testTimeColors(logger){
    var page=new Page();
    var canvas=new Toybox.Graphics.BufferedBitmap({:width=>52,:height=>60});
    page.d=canvas.getDc();
    for(var mode=0;mode<2;mode++){
        page.applyTheme(mode==1);
        for(var i=1;i<=64;i++){
            var c=page.prepareClock(i);
            var n=i-1;
            Toybox.Test.assertEqual(c,(n/16)*5570560+((n/4)%4)*21760+(n%4)*85);
            page.digit(26,30,i%10);
        }
        Toybox.Test.assertEqual(page.prepareClock(0),mode==1?0xffffff:0x0055aa);
        page.digit(26,30,0);
    }
    return true;
}

(:test)
function testCustomColor(logger){
    Toybox.Test.assertEqual(nearestClockChoice("#ff8080"),59);
    Toybox.Test.assertEqual(nearestClockChoice("000000"),1);
    Toybox.Test.assertEqual(nearestClockChoice("#ffffff"),64);
    Toybox.Test.assertEqual(nearestClockChoice("2A2B7F"),6);
    Toybox.Test.assertEqual(nearestClockChoice("0055aa"),7);
    Toybox.Test.assertEqual(nearestClockChoice("abcxyz"),0);
    Toybox.Test.assertEqual(nearestClockChoice("123"),0);
    var menu=new SettingsDelegate("TimeColor");
    Toybox.Test.assert(menu.picker("Time")!=null);
    var editor=new HexDelegate();
    Toybox.Test.assert(editor.editor()!=null);
    return true;
}
