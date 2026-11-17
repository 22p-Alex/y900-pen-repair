package harness.runtime;
import java.util.*;
/** Strict JSON object parser; required state fields are flat, arbitrary extra fields are allowed. */
public final class FlatJson {
    private final String text;private int position;
    private FlatJson(String text) { this.text=text; }
    public static Map<String,Object> parse(String text) { FlatJson p=new FlatJson(text);Map<String,Object> result=p.object();p.space();if(p.position!=text.length())p.fail();return result; }
    private void space() { while(position<text.length() && Character.isWhitespace(text.charAt(position)))position++; }
    private void expect(char c) { space();if(position>=text.length() || text.charAt(position++)!=c)fail(); }
    private void fail() { throw new IllegalArgumentException("invalid flat JSON at "+position); }
    private String string() {
        expect('"');StringBuilder b=new StringBuilder();
        while(position<text.length()) { char c=text.charAt(position++);if(c=='"')return b.toString();if(c<32)fail();if(c=='\\') { if(position==text.length())fail();char e=text.charAt(position++);switch(e) { case '"':case '\\':case '/':c=e;break;case 'n':c='\n';break;case 'r':c='\r';break;case 't':c='\t';break;case 'b':c='\b';break;case 'f':c='\f';break;case 'u':if(position+4>text.length())fail();c=(char)Integer.parseInt(text.substring(position,position+4),16);position+=4;break;default:fail(); } }b.append(c); }
        fail();return null;
    }
    private Object value() {
        space();if(position>=text.length())fail();char c=text.charAt(position);
        if(c=='"')return string();if(c=='{')return object();if(c=='[')return array();
        for(String s:new String[]{"true","false","null"})if(text.startsWith(s,position)) { position+=s.length();return s.equals("null")?null:Boolean.valueOf(s); }
        int start=position;if(c=='-')position++;
        if(position>=text.length() || !digit(text.charAt(position)))fail();
        if(text.charAt(position)=='0')position++;else while(position<text.length() && digit(text.charAt(position)))position++;
        boolean decimal=false;
        if(position<text.length() && text.charAt(position)=='.') { decimal=true;position++;digits(); }
        if(position<text.length() && (text.charAt(position)=='e' || text.charAt(position)=='E')) { decimal=true;position++;if(position<text.length() && (text.charAt(position)=='+' || text.charAt(position)=='-'))position++;digits(); }
        String number=text.substring(start,position);
        try { return decimal?new java.math.BigDecimal(number):Long.valueOf(number); }catch(NumberFormatException e) { fail();return null; }
    }
    private boolean digit(char c) { return c>='0' && c<='9'; }
    private void digits() { int start=position;while(position<text.length() && digit(text.charAt(position)))position++;if(start==position)fail(); }
    private List<Object> array() {
        expect('[');List<Object> out=new ArrayList<>();space();
        if(position<text.length() && text.charAt(position)==']') { position++;return out; }
        while(true) { out.add(value());space();if(position>=text.length())fail();char c=text.charAt(position++);if(c==']')return out;if(c!=',')fail(); }
    }
    private Map<String,Object> object() { expect('{');Map<String,Object> out=new LinkedHashMap<>();space();if(position<text.length() && text.charAt(position)=='}') { position++;return out; }while(true) { String key=string();expect(':');if(out.containsKey(key))fail();out.put(key,value());space();if(position>=text.length())fail();char c=text.charAt(position++);if(c=='}')return out;if(c!=',')fail(); } }
    public static String quote(String value) { StringBuilder b=new StringBuilder("\"");for(char c:value.toCharArray()) { if(c=='"' || c=='\\')b.append('\\').append(c);else if(c<32)b.append(String.format("\\u%04x",(int)c));else b.append(c); }return b.append('"').toString(); }
}
