# RF_segmentation

Migrating cells leave behind trails of membrane attached to the matrix on culture dishes or in tissues and these membranes are known as retraction fibers (RFs). They are important sites for cell-cell communication, display and secretion of multiple molecules. RF_Segmentation is a Fiji/ImageJ macro workflow for segmenting retraction fiber (RF) trails using membrane markers. It identifies both proximal and distal RFs, distinguishes them from cell body membranes, and exports segmented RFs as regions of interest (ROIs) for downstream quantitative analysis.

## Software requirements and compatibility

This macro has been tested in Fiji (ImageJ version 1.54p). Compatibility with other versions of Fiji/ImageJ has not been tested.

## Imaging data acquisition

**Imaging equipment:** The workflow has been tested on fluorescence images acquired using the following microscopy systems:

- Zeiss Axio Imager equipped with ApoTome 2
- Andor Dragonfly spinning disk confocal microscope
- Zeiss LSM 880 equipped with Airyscan

**Objectives:** 40×, 63× and 100× objectives with a numerical aperture > 1.2.

**Input file requirements:**

- TIFF images (.tif).
- Multichannel 2D images or maximum intensity projections (MIPs) of z-stacks.
- At least one membrane-labelled channel for RF segmentation.
- The workflow has been optimised for WGA-labelled images.

## Sample data and output

Zenodo link **(placeholder)**

## Workflow and processing steps

The workflow consists of the following sequential steps:

1. **Reference channel selection:** The user selects the membrane-labelled reference channel for RF segmentation.
2. **Whole cell membrane segmentation:** Gaussian filtering and MinError automatic thresholding are applied to generate a binary mask containing both cell bodies and RF trails.
3. **Cell body segmentation:** Median filtering and Li automatic thresholding are applied to the reference channel to preferentially segment cell bodies. Hole filling, particle size filtering and ROI enlargement are subsequently performed to generate a cell body removal ROI.
4. **RF segmentation:** Cell body regions are excluded from the whole membrane mask to generate an initial RF segmentation.
5. **RF mask refinement:** ROI enlargement and particle size filtering are applied to identify larger connected regions. The resulting ROI is intersected with the initial RF ROI to generate the refined RF segmentation.
6. **Segmentation review:** The workflow pauses for the user to visually inspect the segmentation results. If the segmentation is unsatisfactory, the **thresholding methods** (line 109 and 131) can be adjusted in the macro and the analysis repeated. **Line numbers unverified.**
7. **RF area quantification:** The area of the refined RF ROI is measured using the ImageJ measurement function.
8. **Data export:** Intermediate images, segmentation masks and ROI files are saved in individual output folders corresponding to each input image. Quantitative results are exported for downstream analysis.

## Key parameters

## Optimised for wheat-germ agglutinin (WGA) staining

**Line numbers are unverified. Check them against the final version of the macro.**

| **Processing step** | **Parameter** | **Setting** | **Line#** |
| --- | --- | --- | --- |
| Reference channel selection | Channel | WGA staining channel | 71 |
| Whole cell mask | Gaussian blur sigma | 2 | 108 |
| Whole cell mask | Thresholding method | MinError | 109 |
| Cell body segmentation | Median filter radius | 10 | 130 |
| Cell body segmentation | Thresholding method | Li | 131 |
| Cell body segmentation | Minimum particle size | 8 | 135 |
| Cell body removal ROI | ROI enlargement | 5 | 144 |
| Initial RF mask | Thresholding method | Default | 156 |
| RF mask refinement | ROI enlargement | 2 | 170 |
| RF mask refinement | Minimum particle size | 55 | 173 |
