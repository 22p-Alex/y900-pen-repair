package harness.runtime;
import java.net.*;
import java.nio.file.*;
/** Child-first for ONLY production package prefixes; Android/Xposed/runtime/spy types stay shared. */
public final class IsolatedProductionLoader extends URLClassLoader {
    private final String prefix;
    public IsolatedProductionLoader(String prefix) throws MalformedURLException {
        super(new URL[]{Paths.get(System.getProperty("harness.root"),".build/classes").toUri().toURL()},BridgeParent.class.getClassLoader());
        this.prefix=prefix;
    }
    private static final class BridgeParent {}
    @Override protected Class<?> loadClass(String name,boolean resolve) throws ClassNotFoundException {
        synchronized(getClassLoadingLock(name)) {
            Class<?> type=findLoadedClass(name);
            if(type==null) {
                if(name.startsWith(prefix)) { try { type=findClass(name); }catch(ClassNotFoundException e) { type=super.loadClass(name,false); } }
                else type=super.loadClass(name,false);
            }
            if(resolve)resolveClass(type);return type;
        }
    }
}
