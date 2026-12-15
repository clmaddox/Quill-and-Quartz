import Toybox.Application;
import Toybox.Graphics;
import Toybox.WatchUi;

const HEX_DIGITS="0123456789ABCDEF";

function hexDigits(raw){
    if(raw==null){return null;}
    var s=raw.toUpper();
    if(s.length()==7 && s.find("#")==0){s=s.substring(1,7);}
    if(s.length()!=6){return null;}
    var digits=[];
    for(var i=0;i<6;i++){
        var n=HEX_DIGITS.find(s.substring(i,i+1));
        if(n==null){return null;}
        digits.add(n);
    }
    return digits;
}

// Map each channel to the nearest of 0, 85, 170 and 255.
function nearestClockChoice(raw){
    var digits=hexDigits(raw);
    if(digits==null){return 0;}
    var index=0;
    for(var i=0;i<6;i+=2){
        var channel=digits[i]*16+digits[i+1];
        index=index*4+((channel+42)/85).toNumber();
    }
    return index+1;
}

class HexDigit extends WatchUi.PickerFactory {
    function initialize(){PickerFactory.initialize();}
    function getSize(){return 16;}
    function getValue(i){return HEX_DIGITS.substring(i,i+1);}
    function getDrawable(i,selected){
        return new WatchUi.Text({:text=>HEX_DIGITS.substring(i,i+1),:font=>Graphics.FONT_SMALL,
            :color=>selected?0x55aaff:Graphics.COLOR_WHITE});
    }
}

class HexDelegate extends WatchUi.PickerDelegate {
    function initialize(){PickerDelegate.initialize();}
    function editor(){
        var defaults=hexDigits(Application.Properties.getValue("TimeHex"));
        if(defaults==null){defaults=hexDigits("0055AA");}
        var pattern=[];
        for(var i=0;i<6;i++){pattern.add(new HexDigit());}
        var title=new WatchUi.Text({:text=>"#RRGGBB",:font=>Graphics.FONT_XTINY,
            :color=>Graphics.COLOR_WHITE});
        return new WatchUi.Picker({:title=>title,:pattern=>pattern,:defaults=>defaults});
    }
    function onCancel(){WatchUi.popView(WatchUi.SLIDE_DOWN);return true;}
    function onAccept(values){
        var hex="";
        for(var i=0;i<6;i++){hex+=values[i];}
        Application.Properties.setValue("TimeHex",hex);
        Application.Properties.setValue("TimeColor",65);
        WatchUi.popView(WatchUi.SLIDE_DOWN);
        WatchUi.requestUpdate();return true;
    }
}
