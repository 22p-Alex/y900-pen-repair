package android.content;
import java.util.*;
public class Intent {
    public static final String ACTION_SCREEN_ON="android.intent.action.SCREEN_ON",ACTION_SCREEN_OFF="android.intent.action.SCREEN_OFF";
    private String action;private final Map<String,Object> extras=new HashMap<>();
    public Intent() {} public Intent(String action) { this.action=action; }
    public String getAction() { return action; }
    public Intent setAction(String value) { action=value;return this; }
    public Intent putExtra(String key,int value) { extras.put(key,value);return this; }
    public Intent putExtra(String key,long value) { extras.put(key,value);return this; }
    public Intent putExtra(String key,boolean value) { extras.put(key,value);return this; }
    public Intent putExtra(String key,String value) { extras.put(key,value);return this; }
    public Intent putExtra(String key,Object value) { extras.put(key,value);return this; }
    public int getIntExtra(String key,int fallback) { Object value=extras.get(key);return value instanceof Number?((Number)value).intValue():fallback; }
    public long getLongExtra(String key,long fallback) { Object value=extras.get(key);return value instanceof Number?((Number)value).longValue():fallback; }
    public boolean getBooleanExtra(String key,boolean fallback) { Object value=extras.get(key);return value instanceof Boolean?(Boolean)value:fallback; }
    public String getStringExtra(String key) { return (String)extras.get(key); }
    @SuppressWarnings("unchecked") public <T> T getParcelableExtra(String key) { return (T)extras.get(key); }
    public <T> T getParcelableExtra(String key,Class<T> type) { return type.cast(extras.get(key)); }
    public boolean hasExtra(String key) { return extras.containsKey(key); }
}
