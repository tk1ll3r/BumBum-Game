package de.greenrobot.event;

import android.util.Log;
import java.lang.reflect.Method;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

/* JADX INFO: loaded from: classes.dex */
class SubscriberMethodFinder {
    private static final int BRIDGE = 64;
    private static final int MODIFIERS_IGNORE = 5192;
    private static final String ON_EVENT_METHOD_NAME = "onEvent";
    private static final int SYNTHETIC = 4096;
    private static final Map methodCache = new HashMap();
    private final Map skipMethodVerificationForClasses = new ConcurrentHashMap();

    SubscriberMethodFinder(List list) {
        if (list != null) {
            Iterator it = list.iterator();
            while (it.hasNext()) {
                Class cls = (Class) it.next();
                this.skipMethodVerificationForClasses.put(cls, cls);
            }
        }
    }

    List findSubscriberMethods(Class cls) {
        List arrayList;
        synchronized (methodCache) {
            arrayList = (List) methodCache.get(cls);
        }
        if (arrayList == null) {
            arrayList = new ArrayList();
            HashMap map = new HashMap();
            StringBuilder sb = new StringBuilder();
            for (Class superclass = cls; superclass != null; superclass = superclass.getSuperclass()) {
                String name = superclass.getName();
                if (name.startsWith("java.") || name.startsWith("javax.") || name.startsWith("android.")) {
                    break;
                }
                try {
                    filterSubscriberMethods(arrayList, map, sb, superclass.getDeclaredMethods());
                } catch (Throwable th) {
                    Method[] methods = cls.getMethods();
                    arrayList.clear();
                    map.clear();
                    filterSubscriberMethods(arrayList, map, sb, methods);
                }
            }
            if (arrayList.isEmpty()) {
                throw new EventBusException("Subscriber " + cls + " has no public methods called onEvent");
            }
            synchronized (methodCache) {
                methodCache.put(cls, arrayList);
            }
        }
        return arrayList;
    }

    private void filterSubscriberMethods(List list, HashMap map, StringBuilder sb, Method[] methodArr) {
        ThreadMode threadMode;
        for (Method method : methodArr) {
            String name = method.getName();
            if (name.startsWith(ON_EVENT_METHOD_NAME)) {
                int modifiers = method.getModifiers();
                Class<?> declaringClass = method.getDeclaringClass();
                if ((modifiers & 1) != 0 && (modifiers & MODIFIERS_IGNORE) == 0) {
                    Class<?>[] parameterTypes = method.getParameterTypes();
                    if (parameterTypes.length == 1 && (threadMode = getThreadMode(declaringClass, method, name)) != null) {
                        Class<?> cls = parameterTypes[0];
                        sb.setLength(0);
                        sb.append(name);
                        sb.append('>').append(cls.getName());
                        String string = sb.toString();
                        Class cls2 = (Class) map.put(string, declaringClass);
                        if (cls2 == null || cls2.isAssignableFrom(declaringClass)) {
                            list.add(new SubscriberMethod(method, threadMode, cls));
                        } else {
                            map.put(string, cls2);
                        }
                    }
                } else if (!this.skipMethodVerificationForClasses.containsKey(declaringClass)) {
                    Log.d(EventBus.TAG, "Skipping method (not public, static or abstract): " + declaringClass + "." + name);
                }
            }
        }
    }

    private ThreadMode getThreadMode(Class cls, Method method, String str) {
        String strSubstring = str.substring(7);
        if (strSubstring.length() == 0) {
            return ThreadMode.PostThread;
        }
        if (strSubstring.equals("MainThread")) {
            return ThreadMode.MainThread;
        }
        if (strSubstring.equals("BackgroundThread")) {
            return ThreadMode.BackgroundThread;
        }
        if (strSubstring.equals("Async")) {
            return ThreadMode.Async;
        }
        if (!this.skipMethodVerificationForClasses.containsKey(cls)) {
            throw new EventBusException("Illegal onEvent method, check for typos: " + method);
        }
        return null;
    }

    static void clearCaches() {
        synchronized (methodCache) {
            methodCache.clear();
        }
    }
}