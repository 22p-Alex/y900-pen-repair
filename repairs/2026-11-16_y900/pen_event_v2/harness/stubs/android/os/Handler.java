package android.os;
import harness.runtime.HostRuntime;
import java.util.*;
public class Handler {
    public interface Callback { boolean handleMessage(Message message); }
    private final Looper looper; private final Callback callback;
    private final Map<Message,Runnable> messages=new IdentityHashMap<>();
    public Handler() { this(Looper.getMainLooper(),null); }
    public Handler(Looper looper) { this(looper,null); }
    public Handler(Callback callback) { this(Looper.getMainLooper(),callback); }
    public Handler(Looper looper,Callback callback) { this.looper=looper;this.callback=callback; }
    public Looper getLooper() { return looper; }
    public boolean post(Runnable r) { return postDelayed(r,0); }
    public boolean postDelayed(Runnable r,long delay) { return postAtTime(r,null,Math.addExact(HostRuntime.clock.now(),Math.max(0,delay))); }
    public boolean postDelayed(Runnable r,Object token,long delay) { return postAtTime(r,token,Math.addExact(HostRuntime.clock.now(),Math.max(0,delay))); }
    public boolean postAtTime(Runnable r,long time) { return postAtTime(r,null,time); }
    public boolean postAtTime(Runnable r,Object token,long time) { HostRuntime.clock.post(this,token,r,time);return true; }
    public void removeCallbacks(Runnable r) { HostRuntime.clock.remove(this,r,null,false); }
    public void removeCallbacksAndMessages(Object token) { HostRuntime.clock.remove(this,null,token,true); messages.entrySet().removeIf(e -> token==null || e.getKey().obj==token); }
    public Message obtainMessage(int what) { return Message.obtain(this,what); }
    public Message obtainMessage(int what,Object obj) { Message m=obtainMessage(what);m.obj=obj;return m; }
    public boolean sendMessage(Message m) { return sendMessageDelayed(m,0); }
    public boolean sendEmptyMessage(int what) { return sendMessage(obtainMessage(what)); }
    public boolean sendEmptyMessageDelayed(int what,long delay) { return sendMessageDelayed(obtainMessage(what),delay); }
    public boolean sendMessageDelayed(Message m,long delay) { return sendMessageAtTime(m,HostRuntime.clock.now()+Math.max(0,delay)); }
    public boolean sendMessageAtTime(Message m,long time) {
        m.target=this;Runnable r=() -> { messages.remove(m);dispatchMessage(m); };messages.put(m,r);return postAtTime(r,m.obj,time);
    }
    public void removeMessages(int what) { Iterator<Map.Entry<Message,Runnable>> it=messages.entrySet().iterator();while(it.hasNext()) { Map.Entry<Message,Runnable> e=it.next();if(e.getKey().what==what) { removeCallbacks(e.getValue());it.remove(); } } }
    public void dispatchMessage(Message m) { if(m.callback!=null)m.callback.run();else if(callback==null || !callback.handleMessage(m))handleMessage(m); }
    public void handleMessage(Message m) {}
}
