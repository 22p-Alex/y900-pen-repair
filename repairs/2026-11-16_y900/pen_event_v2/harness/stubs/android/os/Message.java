package android.os;
public final class Message {
    public int what,arg1,arg2; public Object obj; public Handler target; Runnable callback;
    public static Message obtain() { return new Message(); }
    public static Message obtain(Handler h,int what) { Message m=obtain();m.target=h;m.what=what;return m; }
    public void sendToTarget() { target.sendMessage(this); }
}
