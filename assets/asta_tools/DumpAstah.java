import com.change_vision.jude.api.inf.AstahAPI;
import com.change_vision.jude.api.inf.model.IClass;
import com.change_vision.jude.api.inf.model.IDiagram;
import com.change_vision.jude.api.inf.model.IModel;
import com.change_vision.jude.api.inf.model.INamedElement;
import com.change_vision.jude.api.inf.model.IPackage;
import com.change_vision.jude.api.inf.project.ProjectAccessor;

public class DumpAstah {
    public static void main(String[] args) throws Exception {
        if (args.length < 1) {
            System.err.println("Usage: DumpAstah <project.asta>");
            System.exit(2);
        }

        ProjectAccessor accessor = AstahAPI.getAstahAPI().getProjectAccessor();
        accessor.open(args[0], true, false, true);
        try {
            IModel project = accessor.getProject();
            System.out.println("Project: " + project.getName());
            dump(project, "");
        } finally {
            accessor.close();
        }
    }

    private static void dump(INamedElement element, String indent) throws Exception {
        System.out.println(indent + element.getClass().getSimpleName() + ": " + nameOf(element));

        if (element instanceof IClass) {
            IClass cls = (IClass) element;
            System.out.println(indent + "  attributes=" + cls.getAttributes().length + ", operations=" + cls.getOperations().length);
        }

        for (IDiagram diagram : element.getDiagrams()) {
            System.out.println(indent + "  Diagram: " + diagram.getName() + " presentations=" + diagram.getPresentations().length);
        }

        if (element instanceof IPackage) {
            for (INamedElement child : ((IPackage) element).getOwnedElements()) {
                dump(child, indent + "  ");
            }
        }
    }

    private static String nameOf(INamedElement element) {
        String fullName = element.getFullName("::");
        if (fullName != null && fullName.length() > 0) {
            return fullName;
        }
        return element.getName();
    }
}
