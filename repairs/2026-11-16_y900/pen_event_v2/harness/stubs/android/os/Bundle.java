package android.os;
import java.util.*;
public class Bundle {
    private final Map<String,Object> values=new HashMap<>();
    public void putString(String k,String v) { values.put(k,v); }
    public void putInt(String k,int v) { values.put(k,v); }
    public void putBoolean(String k,boolean v) { values.put(k,v); }
    public String getString(String k) { return (String)values.get(k); }
    public int getInt(String k) { Object v=values.get(k);return v==null?0:((Number)v).intValue(); }
    public boolean getBoolean(String k) { return Boolean.TRUE.equals(values.get(k)); }
}
