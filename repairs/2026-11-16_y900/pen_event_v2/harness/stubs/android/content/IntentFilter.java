package android.content;
import java.util.*;
public class IntentFilter {
    private final Set<String> actions=new LinkedHashSet<>();
    public IntentFilter() {} public IntentFilter(String action) { addAction(action); }
    public void addAction(String action) { actions.add(action); }
    public boolean hasAction(String action) { return actions.contains(action); }
    public int countActions() { return actions.size(); }
    public Set<String> actionsForTest() { return Collections.unmodifiableSet(actions); }
}
