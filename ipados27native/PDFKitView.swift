import SwiftUI
import PDFKit

struct PDFKitView: UIViewControllerRepresentable {
    let url: URL
    
    func makeUIViewController(context: Context) -> PDFViewController {
        return PDFViewController(url: url)
    }
    
    func updateUIViewController(_ uiViewController: PDFViewController, context: Context) {
        uiViewController.updateDocument(with: url)
    }
}

class PDFViewController: UIViewController {
    private let pdfView = PDFView()
    private var documentURL: URL?
    
    init(url: URL) {
        self.documentURL = url
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        pdfView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(pdfView)
        
        NSLayoutConstraint.activate([
            pdfView.topAnchor.constraint(equalTo: view.topAnchor),
            pdfView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            pdfView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            pdfView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
        
        configurePDFView()
        loadPDF()
    }
    
    private func configurePDFView() {
        // Enforcing standard vertical single-page continuous flow
        pdfView.autoScales = true
        pdfView.displayMode = .singlePageContinuous
        pdfView.displayDirection = .vertical
    }
    
    func updateDocument(with url: URL) {
        guard documentURL != url else { return }
        self.documentURL = url
        loadPDF()
    }
    
    private func loadPDF() {
        guard let url = documentURL, let document = PDFDocument(url: url) else { return }
        pdfView.document = document
        
        // Give the file a microsecond to render, then execute the crisp-rendering fix
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { [weak self] in
            guard let self = self else { return }
            
            self.pdfView.minScaleFactor = self.pdfView.scaleFactorForSizeToFit
            self.pdfView.maxScaleFactor = 4.0
            self.pdfView.autoScales = true
            
            // CRISP OVERRIDE TRICK:
            // Forcing PDFKit to slightly alter its display factor and change it back
            // forces the underlying CATiledLayers to dump their low-res blurry cache
            // and rasterize perfectly crisp text on the device's native screen matrix.
            let currentScale = self.pdfView.scaleFactor
            self.pdfView.scaleFactor = currentScale + 0.01
            self.pdfView.scaleFactor = currentScale
            
            // Re-evaluates positions
            self.pdfView.layoutDocumentView()
        }
    }
}
