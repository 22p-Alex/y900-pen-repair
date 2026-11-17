package android.content;

import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

/** Action-only filter used to inspect production subscriptions. */
public class IntentFilter {
    private final List<String> actions = new ArrayList<>();

    public IntentFilter(String action) {
        addAction(action);
    }

    public final void addAction(String action) {
        actions.add(action);
    }

    public final boolean hasAction(String action) {
        return actions.contains(action);
    }

    public List<String> actionsForTest() {
        return Collections.unmodifiableList(new ArrayList<>(actions));
    }
}
