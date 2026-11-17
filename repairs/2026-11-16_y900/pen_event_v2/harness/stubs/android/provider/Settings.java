package android.provider;
import android.content.ContentResolver;
import android.net.Uri;
public final class Settings {
    public static class SettingNotFoundException extends Exception { public SettingNotFoundException(String key) { super(key); } }
    public static final class Global {
        public static final Uri CONTENT_URI=Uri.parse("content://settings/global");
        public static Uri getUriFor(String key) { return Uri.withAppendedPath(CONTENT_URI,key); }
        public static int getInt(ContentResolver r,String key,int fallback) { try { return Integer.parseInt(r.getGlobalForTest(key)); } catch(Exception ignored) { return fallback; } }
        public static int getInt(ContentResolver r,String key) throws SettingNotFoundException { try { return Integer.parseInt(r.getGlobalForTest(key)); }catch(Exception ignored) { throw new SettingNotFoundException(key); } }
        public static boolean putInt(ContentResolver r,String key,int value) { return r.putGlobalForTest(key,Integer.toString(value)); }
        public static String getString(ContentResolver r,String key) { return r.getGlobalForTest(key); }
        public static boolean putString(ContentResolver r,String key,String value) { return r.putGlobalForTest(key,value); }
        public static long getLong(ContentResolver r,String key,long fallback) { try { return Long.parseLong(getString(r,key)); }catch(Exception ignored) { return fallback; } }
        public static boolean putLong(ContentResolver r,String key,long value) { return putString(r,key,Long.toString(value)); }
    }
}
