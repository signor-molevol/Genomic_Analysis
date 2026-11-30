# Interpreting your results

PCA does not need a lot of interpretation, its basically there to support that you are making a sensible comparison, and that differentiation exists between populations. 


<img width="1103" height="957" alt="Screenshot 2026-11-29 at 6 23 27 PM" src="https://github.com/user-attachments/assets/31a7eeb2-368a-490c-9fb4-f39aa3c706c1" />


This is from Table 2, and it does exactly that. However, you may want to see what the top SNPs are separating your populations. When you ran your PCA, you should have also gotten
a file called pca_top_snps.tsv.

It looks like this:

```
PC	chrom	pos_mb	loading	abs_loading
PC1 (16.5%)	2R	23.375309	0.00426904803210127	0.00426904803210127
PC1 (16.5%)	X	0.340575	0.00426904803210127	0.00426904803210127
PC1 (16.5%)	X	0.341735	0.00426904803210127	0.00426904803210127
PC1 (16.5%)	X	0.34861	0.00426904803210127	0.00426904803210127
PC1 (16.5%)	X	0.349088	0.00426904803210127	0.00426904803210127
PC1 (16.5%)	X	0.408468	0.00426904803210127	0.00426904803210127
PC1 (16.5%)	X	0.417146	0.00426904803210127	0.00426904803210127
PC1 (16.5%)	X	0.428006	0.00426904803210127	0.00426904803210127
PC1 (16.5%)	X	0.435631	0.00426904803210127	0.00426904803210127
```

You may want to look at which genes the top SNPs are in, if you want to explore the difference between your populations more. 

The top SNP here is in golgin vesicle 25, which might be nothing. You can look on flybase for genes individually or you can try to use AI to get code to extract them from the GTF file.

<img width="1234" height="415" alt="Screenshot 2026-11-29 at 6 29 01 PM" src="https://github.com/user-attachments/assets/4efd269b-fb33-4218-8cd3-045cd06493a5" />


<img width="1382" height="517" alt="Screenshot 2026-11-29 at 6 28 55 PM" src="https://github.com/user-attachments/assets/2c882b86-628c-4bea-97e4-758fa40fd1b8" />


The next set of top SNPs are actually all grouped in one area, so they may be a lot more interesting. Lets look:

<img width="1379" height="348" alt="Screenshot 2026-11-29 at 6 31 27 PM" src="https://github.com/user-attachments/assets/7cbb3de0-456b-4667-bc54-bf51e3740370" />

Of course the big gene there has no literature out there about it.....

But wait! Here is a preprint that mentions Raleigh Drosophila having a gain of function phenotype for CG32816

```
However, a fraction of protein variants (or other classes of variants)
628 that have been fixed in such regions may be more strongly deleterious, thereby generating
629 compensatory directional selection, as we hypothesize for Marf1 here. Finally, and most directly
630 relevant to the work presented here, Cridland et al. (2020) reported 31 recent gains of AG
631 expression in a Raleigh population sample of D. melanogaster, two of which, Marf1 and
632 CG32816, were fixed.
```

Again, this is just to explore possible interesting avenues other than the one you started with. 

<img width="2100" height="1200" alt="Nhe2" src="https://github.com/user-attachments/assets/af2d31e9-27a3-4541-85a2-94e79e060338" />

<img width="2100" height="1200" alt="mth" src="https://github.com/user-attachments/assets/aa458801-12b2-4c4b-b0ab-0846b3b14a61" />


Table two has two genes that fall within FST outlier regions - Nhe2 and mth. They found this with their fst_outlier_genes_intersect.tsv file. 

```
2L	21110001	21111000	22	0.256773204545455	0	autosomes	0.00635681970509383	TRUE	2L	21104567	21134255	Nhe2
2L	21122001	21123000	8	0.2503241375	0	autosomes	0.00722603887399464	TRUE	2L	21104567	21134255	Nhe2
3L	343001	344000	16	0.27389003125	0	autosomes	0.00428326072386059	TRUE	3L	343377	346957	mth
3L	346001	347000	14	0.350633871428571	0	autosomes	0.000963471849865952	TRUE	3L	343377	346957	mth
```

I would mark the regions with the 'outlier' SNPs and put them on your poster (if you want). Also, if you look at a gene graph and a region outside the gene looks like an outlier but didn't get called,
its because the intersect needs to be told to expand the search region, so you can redo it with larger borders as well. 

Then you can look in your protein file, and see if there are changes present in one population that are not present in the other. For this group in Nhe2, I only found 1. 

```
FBtr0299911	Nhe2	pop2_allele	2L	+	698	21121430	0.7	GGA	GAA	G	E	G698E	missense	FALSE	GGA - Glyc	GAA-Glu
```

I'd like to have us find out if it changes protein function, but I tried doing this with Interpo and it ran for more than 20 minutes with no results. Hopefully I can find someplace
for the class to do this efficiently. 

So, what do these genes do? Do you think that finding these outlier windows constitute a meaningful difference between these populations? Do you think you have found what you are looking for?

I can't really answer that for you. 

Also, I would really encourage digging into your analysis beyond what your initial question was, just to see what else there is in there. 
