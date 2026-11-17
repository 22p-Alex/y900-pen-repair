package de.robv.android.xposed;
import java.lang.reflect.*;
import java.util.*;
public final class XposedHelpers {
    private static final Map<Object,Map<String,Object>> additional=new IdentityHashMap<>();
    public static void resetForTest() { additional.clear(); }
    public static Class<?> findClass(String name,ClassLoader loader) { try { return Class.forName(name,false,loader); }catch(ClassNotFoundException e) { throw new IllegalArgumentException("Missing offline fixture: "+name,e); } }
    public static Class<?> findClassIfExists(String name,ClassLoader loader) { try { return Class.forName(name,false,loader); }catch(ClassNotFoundException e) { return null; } }
    private static Class<?>[] types(ClassLoader loader,Object[] args,int length) { Class<?>[] out=new Class<?>[length];for(int i=0;i<length;i++)out[i]=args[i] instanceof Class<?>?(Class<?>)args[i]:findClass((String)args[i],loader);return out; }
    public static Method findMethodExact(Class<?> type,String name,Object... parameters) { try { Method m=type.getDeclaredMethod(name,types(type.getClassLoader(),parameters,parameters.length));m.setAccessible(true);return m; }catch(ReflectiveOperationException e) { throw new IllegalArgumentException(e); } }
    public static XC_MethodHook.Unhook findAndHookMethod(Class<?> type,String name,Object... args) { return XposedBridge.hookMethod(findMethodExact(type,name,(Object[])types(type.getClassLoader(),args,args.length-1)),(XC_MethodHook)args[args.length-1]); }
    public static XC_MethodHook.Unhook findAndHookMethod(String type,ClassLoader loader,String name,Object... args) { return findAndHookMethod(findClass(type,loader),name,args); }
    public static XC_MethodHook.Unhook findAndHookConstructor(Class<?> type,Object... args) { try { Constructor<?> c=type.getDeclaredConstructor(types(type.getClassLoader(),args,args.length-1));c.setAccessible(true);return XposedBridge.hookMethod(c,(XC_MethodHook)args[args.length-1]); }catch(Exception e) { throw new IllegalArgumentException(e); } }
    public static Field findField(Class<?> type,String name) { for(Class<?> c=type;c!=null;c=c.getSuperclass())try { Field f=c.getDeclaredField(name);f.setAccessible(true);return f; }catch(NoSuchFieldException ignored) {}throw new IllegalArgumentException("Field "+name+" on "+type); }
    public static Object getObjectField(Object obj,String name) { try { return findField(obj.getClass(),name).get(obj); }catch(Exception e) { throw new IllegalArgumentException(e); } }
    public static Object getStaticObjectField(Class<?> type,String name) { try { return findField(type,name).get(null); }catch(Exception e) { throw new IllegalArgumentException(e); } }
    public static void setObjectField(Object obj,String name,Object value) { try { findField(obj.getClass(),name).set(obj,value); }catch(Exception e) { throw new IllegalArgumentException(e); } }
    public static void setStaticObjectField(Class<?> type,String name,Object value) { try { findField(type,name).set(null,value); }catch(Exception e) { throw new IllegalArgumentException(e); } }
    public static int getIntField(Object obj,String name) { return ((Number)getObjectField(obj,name)).intValue(); }
    public static long getLongField(Object obj,String name) { return ((Number)getObjectField(obj,name)).longValue(); }
    public static boolean getBooleanField(Object obj,String name) { return (Boolean)getObjectField(obj,name); }
    public static void setIntField(Object obj,String name,int value) { setObjectField(obj,name,value); }
    public static void setLongField(Object obj,String name,long value) { setObjectField(obj,name,value); }
    public static void setBooleanField(Object obj,String name,boolean value) { setObjectField(obj,name,value); }
    public static int getStaticIntField(Class<?> type,String name) { return ((Number)getStaticObjectField(type,name)).intValue(); }
    public static void setStaticIntField(Class<?> type,String name,int value) { setStaticObjectField(type,name,value); }
    private static Class<?> box(Class<?> c) { if(!c.isPrimitive())return c;if(c==int.class)return Integer.class;if(c==long.class)return Long.class;if(c==boolean.class)return Boolean.class;if(c==byte.class)return Byte.class;if(c==short.class)return Short.class;if(c==char.class)return Character.class;if(c==float.class)return Float.class;if(c==double.class)return Double.class;return Void.class; }
    private static Method compatible(Class<?> type,String name,Object[] args) {
        for(Class<?> c=type;c!=null;c=c.getSuperclass())for(Method m:c.getDeclaredMethods())if(m.getName().equals(name) && m.getParameterCount()==args.length) {
            Class<?>[] p=m.getParameterTypes();boolean ok=true;for(int i=0;i<p.length;i++)if(args[i]!=null && !box(p[i]).isInstance(args[i]))ok=false;
            if(ok) { m.setAccessible(true);return m; }
        }
        throw new IllegalArgumentException("Method "+name+" on "+type);
    }
    public static Object callMethod(Object obj,String name,Object... args) { try { return compatible(obj.getClass(),name,args).invoke(obj,args); }catch(InvocationTargetException e) { throw new IllegalStateException(e.getCause()); }catch(Exception e) { throw new IllegalArgumentException(e); } }
    public static Object callStaticMethod(Class<?> type,String name,Object... args) { try { return compatible(type,name,args).invoke(null,args); }catch(Exception e) { throw new IllegalArgumentException(e); } }
    public static Object newInstance(Class<?> type,Object... args) { for(Constructor<?> c:type.getDeclaredConstructors())if(c.getParameterCount()==args.length)try { c.setAccessible(true);return c.newInstance(args); }catch(ReflectiveOperationException ignored) {}throw new IllegalArgumentException("Constructor "+type); }
    public static Object setAdditionalInstanceField(Object obj,String key,Object value) { return additional.computeIfAbsent(obj,k -> new HashMap<>()).put(key,value); }
    public static Object getAdditionalInstanceField(Object obj,String key) { return additional.getOrDefault(obj,Collections.emptyMap()).get(key); }
    public static Object removeAdditionalInstanceField(Object obj,String key) { Map<String,Object> map=additional.get(obj);return map==null?null:map.remove(key); }
}
