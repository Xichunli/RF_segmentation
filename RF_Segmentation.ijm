/*
 * Retraction Fiber Trails Segmentation Script Developed by Xichun Li (2026)
 * Contact: xichun.li@imb.uq.edu.au
 * Affiliation: Institute for Molecular Bioscience, 
 * The University of Queensland, Australia
 */
 

/*
 * RF_Segmentation
 * Version: 0.1.3
 *
 * Description:
 * A Fiji/ImageJ macro for segmenting macrophage retraction
 * fiber (RF) trails using WGA membrane staining.
 * The workflow identifies proximal and distal RFs,
 * separates them from cell body membranes, and exports
 * segmented RFs as ROIs for downstream quantitative analysis. 
 * This script measures RF areas and exports quantitative results.
 * 
 * Copyright (c) 2026 Xichun Li
 * SPDX-License-Identifier: BSD-3-Clause
 *
 * License: BSD 3-Clause License
 * See the LICENSE file for full license terms.
 *
 * Current scope:
 * Optimised for WGA-labelled membrane images.
 * Future versions may support additional membrane markers.
 */

/*
 * Acknowledgement:
 * Please retain the original copyright and attribution
 * notices when reusing, modifying, or redistributing
 * this code.
 */
 
 
/*
 * ========================================
 * Input image requirements:
 * - Image type: 3-channel composite image (2D or MIP from 3D images, non-Z-stack).
 * - Channel 1 (Ch1): WGA membrane staining for RF segmentation.
 * 
 * ** Parameters **
 * 
 * ========================================
 */
 
//** Initiallization **

run("Select None");
roiManager("Reset");
print("\\Clear");

//** Set up **
runID = d2s(getTime(), 0);
dir_i = getDirectory("Choose input directory");
dir_o = getDirectory("Choose output directory");
newFolder = dir_o + "Output_" + "Run_" + runID + "/";
File.makeDirectory(newFolder);

print("Input:" + dir_i);
print("Output:" + newFolder);


ext = ".tif";
Dialog.create("File Settings");
Dialog.addString("File extension:", ext);
Dialog.addChoice("Select Ref. Channel", newArray("1", "2", "3", "4"), "1"); // This script is optimized for WGA-labelled RFs. 
Dialog.show();

WGA_Ch = parseInt(Dialog.getChoice());

print("File type:" + ext, 
"Selected WGA channel: " + WGA_Ch);



list = getFileList(dir_i);
for (i=0; i <list.length; i++){
	if (File.isDirectory(dir_i + list[i]))
        continue;

    if (!endsWith(list[i], ext))
        continue;
    if (endsWith(list[i], ext)){
		open(dir_i + list[i]);;
	} 
	
	run("Select None");
	roiManager("Reset");
	
print(i+1 + "/" + list.length);

windowtitle = getTitle();
print(windowtitle);

base = File.getNameWithoutExtension(windowtitle);

// ** Whole cell mask **
run("Duplicate...", "duplicate channels=" + WGA_Ch);
rename("WGA");
run("Duplicate...", " ");


run("Gaussian Blur...", "sigma=2");
setAutoThreshold("MinError dark"); //Test different thresholding methods to ensure that both cell bodies and RF trails are included
run("Convert to Mask");
rename("Whole");

run("Analyze Particles...", "show=Masks"); 
selectImage("Mask of Whole");
run("Invert");
rename("Whole_clean");
run("Create Selection");
if (selectionType()!=-1){
	roiManager("add");
	roiManager("Select",roiManager("count")-1);
	roiManager("Rename", "Whole_Cell");
}

// ** RF Segmentation **
selectImage("WGA");

run("Duplicate...", "title = WGA-1");
selectImage("WGA-1");

run("Median...", "Redius=10"); 
setAutoThreshold("Li"); // Test different thresholding methods to ensure only cell bodies are included, excluding RF trails. 
run("Convert to Mask");
run("Invert");
run("Fill Holes");
run("Analyze Particles...", "size=8-Infinity show=Masks");
run("Invert");
run("Create Selection");



if (selectionType() == -1)
     exit("No WGA removal region detected.");

 run("Enlarge...", 5);

 roiManager("Add");
 removeROI = roiManager("count") - 1;
 roiManager("Select", removeROI);
 roiManager("Rename", "Remove");


selectImage("Whole_clean");
roiManager("Select", removeROI);
run("Clear");
run("Select None");
setAutoThreshold("Default");
run("Convert to Mask");
run("Invert");
run("Create Selection");

 if (selectionType() == -1)
     exit("No RF region detected.");

 roiManager("Add");
 RFROI = roiManager("count") - 1;
 roiManager("Select", RFROI);
 roiManager("Rename", "RF");

// ** Clean up **
run("Enlarge...", "enlarge = 2");
run("Fill", "slice");
run("Select None");
run("Analyze Particles...", "size=55-Infinity show=Masks");
run("Invert");
run("Create Selection");
roiManager("Add");
n = roiManager("count");
if (n > 0) {
    roiManager("Select", n-1);
    roiManager("rename", "RF_Remove");
}

roiManager("Select", newArray(n-2, n-1));
roiManager("AND");
roiManager("add");
roiManager("Select", n);
roiManager("rename", "RF_Clean");

waitForUser("Check RF Segmentation",
    "Please inspect the RF segmentation results.\n\n" +
    "If the segmentation is unsatisfactory, adjust " +
    "the thresholding methods in the script and rerun.\n\n" +
    "Click OK to proceed with RF area measurement.");

run("Set Measurements...", "area redirect=None decimal=3");
roiManager("Select", n);
roiManager("Measure");
base = File.getNameWithoutExtension(windowtitle);
row = nResults - 1;
setResult("Filename", row, base);
updateResults();

// ** Save mask files and Results **
selectWindow(windowtitle);
close();

while (nImages > 0) {
    
    selectImage(1);

	title = getTitle();
    fileName = File.getNameWithoutExtension(title);
    savePath = newFolder + base + '/';
    File.makeDirectory(savePath);

    //print("Saving: " + savePath);
    saveAs("Tiff", savePath + fileName + ".tif");
    close();
}

// Save ROIs
roiManager("Save", savePath + fileName + "_ROIs.zip");

}

waitForUser("RF Segmentation: batch processing completed.");
