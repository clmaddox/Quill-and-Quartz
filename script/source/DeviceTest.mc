(:test)
function testWatchFace(logger){
    var width=Toybox.System.getDeviceSettings().screenWidth;
    Toybox.Test.assert(width==240 || width==260 || width==280);
    // Exercise the full drawing path on a narrow buffer to fit small watch heaps.
    var canvas=makeBuffer({:width=>width,:height=>24});
    var page=new Page();
    var info=Toybox.ActivityMonitor.getInfo();
    for(var mode=0;mode<2;mode++){
        page.applyTheme(mode==1);
        page.onUpdate(canvas.getDc());
        Toybox.Test.assertEqual(page.inset,(width-240)/2);
        page.d=canvas.getDc();
        for(var slot=0;slot<8;slot++){
            var value=page.readField(slot,info);
            page.drawField(slot,78,value,10,true);
            page.drawField(slot,162,null,10,false);
        }
        page.footer(false,0,100);
        page.footer(true,2,5);
        page.d=null;
    }
    logger.debug(Toybox.System.getDeviceSettings().partNumber);
    return true;
}
