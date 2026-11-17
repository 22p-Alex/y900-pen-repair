package android.content;
import android.database.ContentObserver;
import android.net.Uri;
import harness.runtime.HostRuntime;
import java.util.*;
public class ContentResolver {
    private static final class Subscription {
        final Uri uri;final boolean descendants;final ContentObserver observer;
        Subscription(Uri uri,boolean descendants,ContentObserver observer) { this.uri=uri;this.descendants=descendants;this.observer=observer; }
        boolean matches(Uri other) { return uri.equals(other) || descendants && other.toString().startsWith(uri+"/"); }
    }
    private final List<Subscription> observers=new ArrayList<>();
    private final Map<String,String> global=new HashMap<>();
    public void registerContentObserver(Uri uri,boolean descendants,ContentObserver observer) { observers.add(new Subscription(uri,descendants,observer));HostRuntime.note("OBSERVER "+uri); }
    public void registerContentObserver(Uri uri,boolean descendants,ContentObserver observer,int userHandle) { registerContentObserver(uri,descendants,observer); }
    public void unregisterContentObserver(ContentObserver observer) { observers.removeIf(s -> s.observer==observer); }
    public void notifyChange(Uri uri,ContentObserver source) { for(Subscription s:new ArrayList<>(observers))if(s.matches(uri) && (source!=s.observer || s.observer.deliverSelfNotifications()))s.observer.dispatchChange(source==s.observer,uri); }
    public void notifyChange(Uri uri,ContentObserver source,int flags) { notifyChange(uri,source); }
    public String getGlobalForTest(String key) { return global.get(key); }
    public boolean putGlobalForTest(String key,String value) { String previous=global.put(key,value);if(!Objects.equals(previous,value))notifyChange(android.provider.Settings.Global.getUriFor(key),null);return true; }
    public int observerCountForTest() { return observers.size(); }
    public boolean subscribedForTest(Uri uri) { return observers.stream().anyMatch(s -> s.matches(uri)); }
}
