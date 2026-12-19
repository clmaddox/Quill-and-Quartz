import Toybox.Math;
import Toybox.Application;
import Toybox.WatchUi;
import Toybox.Graphics;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.Weather;
import Toybox.Position;
import Toybox.ActivityMonitor;
import Toybox.SensorHistory;

// Connect IQ 4 puts buffered bitmaps in the graphics pool.
function makeBuffer(options){
    if(Graphics has :createBufferedBitmap){
        return Graphics.createBufferedBitmap(options).get();
    }
    return new Graphics.BufferedBitmap(options);
}

class Daybook extends Application.AppBase {
    function initialize() { AppBase.initialize(); }
    function onSettingsChanged(){WatchUi.requestUpdate();}
    function getSettingsView(){
        var menu=new WatchUi.Menu2({:title=>Rez.Strings.Name});
        menu.addItem(new WatchUi.MenuItem(Rez.Strings.ThemeTitle,null,"Theme",null));
        menu.addItem(new WatchUi.MenuItem(Rez.Strings.LeftTitle,null,"LeftMetric",null));
        menu.addItem(new WatchUi.MenuItem(Rez.Strings.MetricTitle,null,"Metric",null));
        menu.addItem(new WatchUi.MenuItem(Rez.Strings.TimeTitle,null,"TimeColor",null));
        return [menu,new SettingsDelegate(null)];
    }
    function getInitialView() { return [new Page()]; }
}

class SettingsDelegate extends WatchUi.Menu2InputDelegate {
    var key;
    function initialize(propertyName){
        Menu2InputDelegate.initialize();
        key=propertyName;
    }
    function options(){
        if(key=="Theme"){return [Rez.Strings.ThemeChoice0,Rez.Strings.ThemeChoice1,Rez.Strings.ThemeChoice2];}
if(key=="LeftMetric" || key=="Metric"){return [Rez.Strings.MetricChoice0,Rez.Strings.MetricChoice1,Rez.Strings.MetricChoice2,Rez.Strings.MetricChoice3,Rez.Strings.MetricChoice4,Rez.Strings.MetricChoice5,Rez.Strings.MetricChoice6,Rez.Strings.MetricChoice7];}
        if(key=="TimeColor"){return [Rez.Strings.Time0,Rez.Strings.Time1,Rez.Strings.Time2,Rez.Strings.Time3,Rez.Strings.Time4,Rez.Strings.Time5,Rez.Strings.Time6,Rez.Strings.Time7,Rez.Strings.Time8,Rez.Strings.Time9,Rez.Strings.Time10,Rez.Strings.Time11,Rez.Strings.Time12,Rez.Strings.Time13,Rez.Strings.Time14,Rez.Strings.Time15,Rez.Strings.Time16,Rez.Strings.Time17,Rez.Strings.Time18,Rez.Strings.Time19,Rez.Strings.Time20,Rez.Strings.Time21,Rez.Strings.Time22,Rez.Strings.Time23,Rez.Strings.Time24,Rez.Strings.Time25,Rez.Strings.Time26,Rez.Strings.Time27,Rez.Strings.Time28,Rez.Strings.Time29,Rez.Strings.Time30,Rez.Strings.Time31,Rez.Strings.Time32,Rez.Strings.Time33,Rez.Strings.Time34,Rez.Strings.Time35,Rez.Strings.Time36,Rez.Strings.Time37,Rez.Strings.Time38,Rez.Strings.Time39,Rez.Strings.Time40,Rez.Strings.Time41,Rez.Strings.Time42,Rez.Strings.Time43,Rez.Strings.Time44,Rez.Strings.Time45,Rez.Strings.Time46,Rez.Strings.Time47,Rez.Strings.Time48,Rez.Strings.Time49,Rez.Strings.Time50,Rez.Strings.Time51,Rez.Strings.Time52,Rez.Strings.Time53,Rez.Strings.Time54,Rez.Strings.Time55,Rez.Strings.Time56,Rez.Strings.Time57,Rez.Strings.Time58,Rez.Strings.Time59,Rez.Strings.Time60,Rez.Strings.Time61,Rez.Strings.Time62,Rez.Strings.Time63,Rez.Strings.Time64];}
        return [];
    }
    function picker(title){
        var menu=new WatchUi.Menu2({:title=>title});
        var items=options();
        var selected=Application.Properties.getValue(key);
        if(key=="TimeColor"){
            menu.addItem(new WatchUi.MenuItem(Rez.Strings.CustomHex,null,65,null));
            selected=selected==65?0:(selected==null?1:selected+1);
        }
        for(var i=0;i<items.size();i++){
            menu.addItem(new WatchUi.MenuItem(items[i],null,i,null));
        }
        menu.setFocus(selected!=null && selected>=0 && selected<(key=="TimeColor"?66:items.size())?selected:0);
        return menu;
    }
    function onSelect(item){
        if(key==null){
            var delegate=new SettingsDelegate(item.getId());
            var title=item.getId()=="TimeColor"?Rez.Strings.TimeTitle:item.getId()=="Theme"?Rez.Strings.ThemeTitle:(item.getId()=="LeftMetric"?Rez.Strings.LeftTitle:Rez.Strings.MetricTitle);
            WatchUi.pushView(delegate.picker(title),delegate,WatchUi.SLIDE_UP);
        }else if(key=="TimeColor" && item.getId()==65){
            var editor=new HexDelegate();
            WatchUi.switchToView(editor.editor(),editor,WatchUi.SLIDE_UP);
        }else{
            Application.Properties.setValue(key,item.getId());
            WatchUi.popView(WatchUi.SLIDE_DOWN);
            WatchUi.requestUpdate();
        }
    }
}

class Page extends WatchUi.WatchFace {
    var ink=0x000055, blue=0x0055aa, red=0xff0055, gold=0xffaa00, white=0xffffff;
    var d;
    // Center the original 240 px artwork without resampling the pen strokes.
    var inset=0;
    var letters, paper;
    var dark=false, lastRise=null, lastSet=null;
    function useNight(start,end,current){
        if(start!=null && end!=null && start!=end){
            lastRise=start;
            lastSet=end;
        }
        if(lastRise==null){return false;}
        return lastRise<lastSet ? (current<lastRise || current>=lastSet)
                                : (current<lastRise && current>=lastSet);
    }
    function darkForTheme(mode,night){
        return mode==1?false:(mode==2?true:night);
    }
    function applyTheme(night){
        if(dark==night){return;}
        dark=night; clockStrip=null; art=null;
        letters=null;
        paper=null;
        ink=night?0xffffff:0x000055;
        blue=night?0x55aaff:0x0055aa;
        red=night?0xff5555:0xff0055;
        white=night?0x000000:0xffffff;
    }
    // Handwritten glyphs in a 30 by 50 cell.
    const alphabet="0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ-:°?%abcdeghilnoprtuvykm";
    function initialize(){ WatchFace.initialize(); }
    function pen(c,w){ d.setColor(c,Graphics.COLOR_TRANSPARENT); d.setPenWidth(w); }
    var clockStrip, clockChoice=0;
    // The display uses four levels per RGB channel. Match the strip's
    // two antialiasing shades to the current paper without tinting the paper.
    function clockShade(choice,coverage,night){
        var n=choice-1;
        var color=0;
        for(var shift=0;shift<=16;shift+=8){
            var v=((n%4)*coverage+(night?0:3)*(3-coverage)+1)/3;
            color=color | (v.toNumber()*85 << shift);
            n=(n/4).toNumber();
        }
        return color;
    }
    function prepareClock(choice){
        if(choice==65){choice=nearestClockChoice(Application.Properties.getValue("TimeHex"));}
        if(choice==null || choice<0 || choice>64){choice=0;}
        if(choice!=clockChoice){clockStrip=null;clockChoice=choice;}
        if(choice==0){return dark?ink:blue;}
        var color=clockShade(choice,3,dark);
        if(clockStrip==null){
            var clear=Graphics.COLOR_TRANSPARENT;
            var strip=makeBuffer({:width=>520,:height=>60,
                :palette=>[clear,0x555555,0xaaaaaa,0xffffff]});
            var dc=strip.getDc();
            dc.setColor(0xffffff,clear);
            dc.clear();
            dc.drawBitmap(0,0,WatchUi.loadResource(Rez.Drawables.ClockNight));
            strip.setPalette([clear,clockShade(choice,1,dark),clockShade(choice,2,dark),color]);
            clockStrip=strip;
        }
        return color;
    }
    function digit(x,y,n){
        if(clockStrip==null){
            clockStrip=WatchUi.loadResource(dark?Rez.Drawables.ClockNight:Rez.Drawables.ClockDay);
        }
        d.setClip(inset+x-26,inset+y-30,52,60);
        d.drawBitmap(inset+x-26-n*52,inset+y-30,clockStrip);
        d.clearClip();
    }
    // Pre-rendered edge coverage keeps the small curves smooth on a 64-color screen.
    function label(x,y,s,scale){
        if(letters==null){letters=WatchUi.loadResource(dark?Rez.Drawables.NightLetters:Rez.Drawables.Letters);}
        var small=scale<0.2;
        var keys=small?"0123456789%":alphabet;
        var gap=small?7:(s.length()>5?8:9);
        var origin=x-((s.length()-1)*gap/2).toNumber();
        for(var i=0;i<s.length();i++){
            var n=keys.find(s.substring(i,i+1));
            if(n==null){continue;}
            if(small){n+=60;}
            var left=origin+i*gap-6;
            d.setClip(inset+left,inset+y-9,12,18);
            d.drawBitmap(inset+left-(n%12)*12,inset+y-9-(n/12).toNumber()*18,letters);
            d.clearClip();
        }
    }
    function hour(h){ if(!System.getDeviceSettings().is24Hour){return (h+11)%12+1;} return h; }
    function solarLabel(a){
        if(a==null){return "--:--";}
        return hour(a.hour).toString()+":"+a.min.format("%02d");
    }
    // Local midnight at both ends, noon at the crown.
    function daylight(rise,set,now,loc){
        var a=rise==null?null:Gregorian.info(rise,Time.FORMAT_SHORT);
        var z=set==null?null:Gregorian.info(set,Time.FORMAT_SHORT);
        var start=a==null?0:a.hour*60+a.min;
        var end=z==null?0:z.hour*60+z.min;
        var current=now.hour*60+now.min;
        var night=useNight(a==null?null:start,z==null?null:end,current);
        applyTheme(darkForTheme(Application.Properties.getValue("Theme"),night));
        if(dark){
            if(paper==null){paper=WatchUi.loadResource(Rez.Drawables.Paper);}
            for(var col=inset>0?-48:0;col<240+inset;col+=48){
                for(var row=inset>0?-48:0;row<240+inset;row+=48){d.drawBitmap(inset+col,inset+row,paper);}
            }
        }else{
            d.setColor(ink,white);d.clear();
            pen(0xaaffff,1);
            var edge=239+2*inset;
            for(var line=inset%16;line<=edge;line+=16){
                d.drawLine(line,0,line,edge);
                d.drawLine(0,line,edge,line);
            }
        }
        var x=0,y=0;
        if(art==null){art=WatchUi.loadResource(dark?Rez.Drawables.PenNight:Rez.Drawables.PenDay);}
        if(a==null || z==null){arcPart(32,208,2);}
        else{
            var left=boundary(start);
            var right=boundary(end);
            if(start<=end){
                arcPart(32,left,0);arcPart(left,right,1);arcPart(right,208,0);
            }else{
                arcPart(32,right,1);arcPart(right,left,0);arcPart(left,208,1);
            }
        }
        var marker=(now.hour*60+now.min-720)*0.00125;
        x=Math.round(120+109*Math.sin(marker)).toNumber();
        y=Math.round(120-109*Math.cos(marker)).toNumber();
        symbol(31,x,y);
        pen(ink,2);
        if(a==null || z==null){
            label(120,34,"--:--",0.22);
            return night;
        }
        var eventTime=night?a:z;
        if((night && current>=start) || (!night && current>=end)){
            // Aim for tomorrow at midday even when the clocks change overnight.
            var tomorrow=Time.today().add(new Time.Duration(36*3600));
            var nextEvent=night?Weather.getSunrise(loc,tomorrow):Weather.getSunset(loc,tomorrow);
            eventTime=nextEvent==null?null:Gregorian.info(nextEvent,Time.FORMAT_SHORT);
        }
        symbol(night?1:0,100,34);
        label(130,34,solarLabel(eventTime),0.22);
        return night;
    }
    var art;
    function boundary(minute){
        return Math.round(120+109*Math.sin((minute-720)*0.00125)).toNumber();
    }
    function arcPart(left,right,band){
        if(right<=left){return;}
        d.setClip(inset+left,inset+7,right-left,48);
        d.drawBitmap(inset+32,inset+7-band*48,art);
        d.clearClip();
    }
    function symbol(n,x,y){
        var col=n%8, row=(n/8).toNumber();
        d.setClip(inset+x-11,inset+y-11,22,22);
        d.drawBitmap(inset+x-11-col*22,inset+y-155-row*22,art);
        d.clearClip();
    }
    function sky(c,night){
        if(c==null || c==53){label(146,64,"?",0.22);return;}
        var id=13;
        if([0,23,40].indexOf(c)>=0){id=night?9:8;}
        else if([1,22,52].indexOf(c)>=0){id=night?11:10;}
        else if([2,20].indexOf(c)>=0){id=12;}
        else if([5,32,36,41,42].indexOf(c)>=0){id=17;}
        else if([8,9,29,30,33,35,37,38,39].indexOf(c)>=0){id=16;}
        else if([6,12,28].indexOf(c)>=0){id=15;}
        else if([4,7,10,16,17,18,19,21,34,43,44,46,47,48,50,51].indexOf(c)>=0){id=14;}
        symbol(id,146,64);
    }
    function stepBox(index,amount){
        var fill=amount<=0?0:(amount>=12?12:amount);
        symbol(18+fill,84+index*18,159);
    }
    // A gap in the newest sample is common during movement or a sensor restart.
    function recent(history,minimum,maximum){
        for(var i=0;i<60;i++){
            var sample=history.next();
            if(sample==null){break;}
            var value=sample.data;
            if(value!=null && value>=minimum && value<=maximum){return sample;}
        }
        return null;
    }
    function readField(choice,info){
        if(choice==2){return info.calories;}
        if(choice==3){return info.distance;}
        if(choice==4){return info.floorsClimbed;}
        if(choice==5){return info.activeMinutesDay==null?null:info.activeMinutesDay.total;}
        if(choice==7){return null;}
        var options={:period=>new Time.Duration(choice==6?120:900),:order=>SensorHistory.ORDER_NEWEST_FIRST};
        var sample=null;
        if(choice==6){
            var rates=SensorHistory.getHeartRateHistory(options);
            sample=recent(rates,1,254);
        }else if(choice==1){
            sample=recent(SensorHistory.getBodyBatteryHistory(options),0,100);
        }else{
            sample=recent(SensorHistory.getStressHistory(options),0,100);
        }
        return sample==null?null:sample.data.toNumber();
    }
    function lean(y){return Math.round((186-y)*0.255).toNumber();}
    function path(x,y,p){
        for(var i=2;i<p.size();i+=2){
            if(p[i]<0 || p[i-2]<0){continue;}
            var a=y+p[i-1],b=y+p[i+1];
            d.drawLine(inset+x+p[i-2]+lean(a),inset+a,inset+x+p[i]+lean(b),inset+b);
        }
    }
    function shade(x,y,w,h){
        for(var row=y;row<y+h;row++){
            d.fillRectangle(inset+x+lean(row),inset+row,w,1);
        }
    }
    function drawField(choice,center,value,goal,miles){
        if(choice==7){return;}
        var valid=value!=null && value>=0;
        var x=center-16;
        pen(ink,1);
        if(choice==0){
            if(valid){symbol(value<25?3:(value<=40?4:5),x,186);}
        }else if(choice==1){
            if(valid && value>0){
                var height=Math.ceil(value*10.0/100).toNumber();
                pen(value<=20?red:(value<=50?gold:(dark?0x55ffaa:0x00aa55)),1);
                shade(x-3,192-height,7,height);
            }
            symbol(53,x,186);
        }else if(choice==2){
            symbol(50,x,186);
        }else if(choice==3){
            var unit=miles?"mi":"km";
            var tenths=valid?Math.round(value*10.0/(miles?160934.4:100000.0)).toNumber():0;
            var whole=valid?(tenths/10).toNumber().toString():"--";
            var start=center-6-((whole.length()*9)/2).toNumber();
            if(whole.length()<=3){
                symbol(52,start-14,186);
            }
            label(center-10,186,whole,0.22);
            var dotX=center-9+((whole.length()*9)/2).toNumber();
            if(valid){
                pen(ink,1);d.fillCircle(inset+dotX,inset+191,1);
                label(dotX+7,186,(tenths%10).toString(),0.22);
            }
            label(dotX+23,186,unit,0.22);
            return;
        }else if(choice==4){
            var hasGoal=valid && goal!=null && goal>0;
            if(hasGoal){
                var progress=value>=goal?15:Math.floor(value*15.0/goal).toNumber();
                pen(dark?0x55ffaa:0x00aa55,1);
                for(var i=0;i<3;i++){
                    var part=progress-5*i;
                    if(part>0){shade(x-7+5*i,191-5*i,part>=5?5:part,4+5*i);}
                }
            }
            pen(blue,2);path(x-8,180,[0,10,5,10,5,5,10,5,10,0,15,0]);
            if(hasGoal && value>=goal){
                pen(dark?0x55ffaa:0x00aa55,2);path(x-10,178,[0,4,3,7,9,0]);
            }else{path(x-9,178,[0,7,6,1,-1,0,1,1,6,1,6,6]);}
        }else if(choice==5){
            symbol(51,x,186);
            if(valid){
                var angle=(value%60)*0.104719755;
                pen(red,2);d.drawLine(inset+x,inset+187,inset+x+Math.round(5*(Math.sin(angle)+0.255*Math.cos(angle))).toNumber(),inset+187-Math.round(5*Math.cos(angle)).toNumber());
            }
        }else if(choice==6){
            symbol(2,x,186);
        }
        var text=valid?value.toString():"--";
        label(center+(text.length()>3?14:10),186,text,0.22);
    }
    function footer(connected,count,b){
        // The idle bell sits one pixel farther from Bluetooth.
        var shift=b>=100?-2:(b<10?2:0);
        symbol(connected?6:7,83+shift,210);
        var pending=count!=null && count>0;
        symbol(pending?49:48,(pending?106:105)+shift+(connected?0:2),210);
        var charge=b<=0?0:(b<20?1:Math.round(b*0.08).toNumber());
        symbol(32+charge,130+shift,210);
        label(152+shift+(b>=100?3:(b<10?-4:0)),210,b.toString()+"%",0.18);
    }

    function onUpdate(dc){
        d=dc;
        inset=((dc.getWidth()-240)/2).toNumber();
        var settings=System.getDeviceSettings();
        var now=System.getClockTime();
        var info=ActivityMonitor.getInfo();
        var steps=info.steps, goal=info.stepGoal;
        var left=Application.Properties.getValue("LeftMetric");
        var right=Application.Properties.getValue("Metric");
        if(left==null){left=6;}
        if(right==null){right=0;}
        var w=Weather.getCurrentConditions();
        var loc=null, rise=null, set=null, temp="--", cond=null;
        var t=Time.now();
        if(w!=null){
            cond=w.condition;
            if(w.temperature!=null){
                var v=w.temperature;
                if(settings.temperatureUnits==System.UNIT_STATUTE){v=v*1.8+32;}
                temp=v.toFloat().format("%.0f")+"°";
            }
            loc=w.observationLocationPosition;
        }
        // Only read an existing fix. Never start a GPS session from the face.
        if(loc==null){loc=Position.getInfo().position;}
        if(loc!=null){
            rise=Weather.getSunrise(loc,t);
            set=Weather.getSunset(loc,t);
        }


        var date=Gregorian.info(t,Time.FORMAT_SHORT);
        var days=["Sun","Mon","Tue","Wed","Thu","Fri","Sat"];
        var months=["Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"];
        var day=days[date.day_of_week-1]+" "+date.day.toString()+" "+months[date.month-1];
        var b=System.getSystemStats().battery.toNumber();
        var night=daylight(rise,set,now,loc);
        pen(dark?ink:0x000000,1);label(75,64,day,0.22);
        var half=(day.length()*8/2).toNumber();
        var bandY=half==36?254:264;
        d.setClip(inset+74-half,inset+71,half*2+2,8);
        d.drawBitmap(inset+50-half,inset+71-bandY,art);
        d.clearClip();
        sky(cond,night);
        pen(ink,2);label(177,64,temp,0.22);
        var h=hour(now.hour);
        var two=h>=10 || settings.is24Hour;
        var shift=two?0:20;
        pen(prepareClock(Application.Properties.getValue("TimeColor")),4);
        if(two){digit(49,110,h/10);}
        digit(87-shift,110,h%10);
        digit(151-shift,110,now.min/10);
        digit(190-shift,110,now.min%10);
        d.fillCircle(inset+122-shift,inset+102,2);d.fillCircle(inset+118-shift,inset+121,2);
        // Five 12-pixel interiors share a continuous 60-pixel fill.
        var validGoal=goal!=null && goal>0;
        var progress=0;
        if(steps!=null && validGoal){
            progress=steps>=goal?60:(steps*60/goal).toNumber();
        }
        pen(ink,1);
        label(49,159,steps==null?"--":steps.toString(),0.22);
        label(191,159,validGoal?goal.toString():"--",0.22);
        for(var m=0;m<5;m++){
            stepBox(m,progress-m*12);
        }
        var first=readField(left,info);
        var second=left==right?first:readField(right,info);
        drawField(left,78,first,info.floorsClimbedGoal,settings.distanceUnits==System.UNIT_STATUTE);
        drawField(right,162,second,info.floorsClimbedGoal,settings.distanceUnits==System.UNIT_STATUTE);
        footer(settings.phoneConnected,settings.notificationCount,b);
        d=null;
    }
}
